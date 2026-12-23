import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:photo_manager/photo_manager.dart';

/// Ek photo ko jaanch ko result
class PhotoInfo {
  final AssetEntity asset;
  final int hash; // dHash (64 bit) - milto julto photo chinna
  final double sharp; // kati chhito/sharp chha (kam = dhamilo)
  final bool screenshot;
  PhotoInfo(this.asset, this.hash, this.sharp, this.screenshot);
  int get pixels => asset.width * asset.height;
}

/// Ek samuha: duplicate / milto julto / screenshot / dhamilo
class PhotoGroup {
  final String kind;
  final List<PhotoInfo> photos;
  PhotoGroup(this.kind, this.photos);
}

// ---------------- Isolate ma chalne kaam (UI nalagos) ----------------

/// thumbnail bytes -> [hash, sharpness*1000]
List<List<int>> _analyzeBatch(List<Uint8List> thumbs) {
  final out = <List<int>>[];
  for (final b in thumbs) {
    final im = b.isEmpty ? null : img.decodeJpg(b) ?? img.decodeImage(b);
    if (im == null) {
      out.add([0, -1]);
      continue;
    }
    final gray = img.grayscale(im);
    // dHash: 9x8 sano photo
    final g = img.copyResize(gray, width: 9, height: 8, interpolation: img.Interpolation.average);
    var h = 0;
    for (var y = 0; y < 8; y++) {
      for (var x = 0; x < 8; x++) {
        h = (h << 1) | (g.getPixel(x, y).r > g.getPixel(x + 1, y).r ? 1 : 0);
      }
    }
    // Laplacian variance (sano thumbnail mai): dhamilo photo ma kam hunchha
    final w = gray.width, hh = gray.height;
    final px = List<num>.filled(w * hh, 0);
    for (var y = 0; y < hh; y++) {
      for (var x = 0; x < w; x++) {
        px[y * w + x] = gray.getPixel(x, y).r;
      }
    }
    var sum = 0.0, sum2 = 0.0, n = 0;
    for (var y = 1; y < hh - 1; y++) {
      final r = y * w;
      for (var x = 1; x < w - 1; x++) {
        final v = 4 * px[r + x] - px[r + x - 1] - px[r + x + 1] - px[r - w + x] - px[r + w + x];
        sum += v;
        sum2 += v * v;
        n++;
      }
    }
    final mean = n == 0 ? 0.0 : sum / n;
    final varr = n == 0 ? 0.0 : sum2 / n - mean * mean;
    out.add([h, (varr * 1000).round()]);
  }
  return out;
}

final _pop8 = List<int>.generate(256, (i) {
  var c = 0, x = i;
  while (x != 0) {
    x &= x - 1;
    c++;
  }
  return c;
});

int _bits(int x) {
  var c = 0;
  for (var k = 0; k < 8; k++) {
    c += _pop8[(x >> (k * 8)) & 0xff];
  }
  return c;
}

/// hashes -> samuha. Chhito: 8 ota tukra ma bucket (distance <= 7 bhaye kam
/// se kam euta tukra ustai hunchha), bucket bhitra matra milaune.
List<List<int>> _groupHashes(List<int> hashes, int maxDist) {
  final n = hashes.length;
  final parent = List<int>.generate(n, (i) => i);
  int find(int i) {
    while (parent[i] != i) {
      parent[i] = parent[parent[i]];
      i = parent[i];
    }
    return i;
  }

  for (var k = 0; k < 8; k++) {
    final buckets = <int, List<int>>{};
    for (var i = 0; i < n; i++) {
      if (hashes[i] == 0) continue;
      buckets.putIfAbsent((hashes[i] >> (k * 8)) & 0xff, () => []).add(i);
    }
    for (final list in buckets.values) {
      if (list.length < 2 || list.length > 3000) continue;
      for (var a = 0; a < list.length; a++) {
        final i = list[a];
        for (var c = a + 1; c < list.length; c++) {
          final j = list[c];
          if (_bits(hashes[i] ^ hashes[j]) <= maxDist) {
            final x = find(i), y = find(j);
            if (x != y) parent[y] = x;
          }
        }
      }
    }
  }
  final m = <int, List<int>>{};
  for (var i = 0; i < n; i++) {
    m.putIfAbsent(find(i), () => []).add(i);
  }
  return m.values.where((g) => g.length > 1).toList();
}

// Top-level helper (closure le State object capture nagaros)
Future<List<List<int>>> _runAnalyze(List<Uint8List> t) => Isolate.run(() => _analyzeBatch(t));
Future<List<List<int>>> _runGroup(List<int> h, int d) => Isolate.run(() => _groupHashes(h, d));

// ---------------- Page ----------------

class PhotoCleanerPage extends StatefulWidget {
  const PhotoCleanerPage({super.key});
  @override
  State<PhotoCleanerPage> createState() => _PhotoCleanerPageState();
}

class _PhotoCleanerPageState extends State<PhotoCleanerPage> {
  bool _scanning = false;
  bool _grouping = false;
  int _done = 0, _total = 0;
  List<PhotoGroup>? _groups;
  final Set<String> _selected = {};
  final Map<String, Future<Uint8List?>> _thumbs = {};
  String? _error;

  static const _labels = {
    'dup': 'Duplicate (ustai photo)',
    'similar': 'Milto julto photo',
    'shot': 'Screenshot',
    'blur': 'Dhamilo photo',
  };

  Future<void> _scan() async {
    final perm = await PhotoManager.requestPermissionExtend();
    if (!perm.hasAccess) {
      setState(() => _error = 'Photo herna permission chahinchha. Settings ma gayera NetBlock lai Photos permission dinus.');
      return;
    }
    setState(() {
      _scanning = true;
      _grouping = false;
      _error = null;
      _groups = null;
      _selected.clear();
      _done = 0;
    });

    final paths = await PhotoManager.getAssetPathList(type: RequestType.image, onlyAll: true);
    if (paths.isEmpty) {
      setState(() {
        _scanning = false;
        _groups = [];
      });
      return;
    }
    final all = paths.first;
    _total = await all.assetCountAsync;
    setState(() {});

    final infos = <PhotoInfo>[];
    const page = 120;
    Future<List<Uint8List>> thumbsOf(List<AssetEntity> assets) => Future.wait(assets.map(
        (a) => a
            .thumbnailDataWithSize(const ThumbnailSize(96, 96), quality: 70)
            .then((t) => t ?? Uint8List(0), onError: (_) => Uint8List(0))));

    var assets = await all.getAssetListPaged(page: 0, size: page);
    var thumbs = await thumbsOf(assets);
    for (var p = 0; assets.isNotEmpty; p++) {
      // Yo page jaanch hundai garda arko page ko thumbnail lyaune
      final analysis = _runAnalyze(thumbs);
      final nextAssets = (p + 1) * page < _total
          ? all.getAssetListPaged(page: p + 1, size: page)
          : Future.value(<AssetEntity>[]);
      final res = await analysis;
      for (var i = 0; i < assets.length; i++) {
        final a = assets[i];
        final path = '${a.relativePath ?? ''}/${a.title ?? ''}'.toLowerCase();
        final isShot = path.contains('screenshot') || (a.subtype & 4) != 0;
        infos.add(PhotoInfo(a, res[i][0], res[i][1] / 1000.0, isShot));
      }
      if (!mounted) return;
      setState(() => _done = infos.length);
      assets = await nextAssets;
      thumbs = assets.isEmpty ? <Uint8List>[] : await thumbsOf(assets);
    }
    if (mounted) setState(() => _grouping = true);

    final hashes = infos.map((e) => e.hash).toList();
    final similar = await _runGroup(hashes, 6);

    final groups = <PhotoGroup>[];
    final inDup = <String>{};
    for (final g in similar) {
      final list = g.map((i) => infos[i]).toList()
        ..sort((a, b) {
          // Ramro photo (thulo resolution, purano) pahila - tyo rakhne
          final c = b.pixels.compareTo(a.pixels);
          return c != 0 ? c : a.asset.createDateTime.compareTo(b.asset.createDateTime);
        });
      final exact = list.every((p) => p.hash == list.first.hash && p.pixels == list.first.pixels);
      groups.add(PhotoGroup(exact ? 'dup' : 'similar', list));
      for (final p in list.skip(1)) {
        _selected.add(p.asset.id); // pahilo bahek aru falne gari chhaneko
        inDup.add(p.asset.id);
      }
      inDup.add(list.first.asset.id);
    }
    final shots = infos.where((p) => p.screenshot && !inDup.contains(p.asset.id)).toList();
    if (shots.isNotEmpty) groups.add(PhotoGroup('shot', shots));
    final blurs = infos
        .where((p) => p.sharp >= 0 && p.sharp < 60 && !p.screenshot && !inDup.contains(p.asset.id))
        .toList();
    if (blurs.isNotEmpty) groups.add(PhotoGroup('blur', blurs));

    groups.sort((a, b) => const ['dup', 'similar', 'shot', 'blur']
        .indexOf(a.kind)
        .compareTo(const ['dup', 'similar', 'shot', 'blur'].indexOf(b.kind)));

    if (!mounted) return;
    setState(() {
      _groups = groups;
      _scanning = false;
      _grouping = false;
    });
  }

  Future<void> _delete() async {
    final ids = _selected.toList();
    if (ids.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${ids.length} ota photo falne?'),
        content: const Text('Chhaneka photo phone bata hataincha. Phone le pheri sodhna sakchha, "Allow" thichnus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Pardaina')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Falnus')),
        ],
      ),
    );
    if (ok != true) return;
    final deleted = (await PhotoManager.editor.deleteWithIds(ids)).toSet();
    if (!mounted) return;
    setState(() {
      _selected.removeAll(deleted);
      for (final g in _groups ?? <PhotoGroup>[]) {
        g.photos.removeWhere((p) => deleted.contains(p.asset.id));
      }
      _groups!.removeWhere((g) => g.photos.isEmpty || ((g.kind == 'dup' || g.kind == 'similar') && g.photos.length < 2));
    });
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${deleted.length} ota photo falyo.')));
  }

  Future<Uint8List?> _thumb(AssetEntity a) =>
      _thumbs.putIfAbsent(a.id, () => a.thumbnailDataWithSize(const ThumbnailSize(240, 240)));

  Widget _tile(PhotoInfo p, {bool best = false}) {
    final sel = _selected.contains(p.asset.id);
    return GestureDetector(
      onTap: () => setState(() => sel ? _selected.remove(p.asset.id) : _selected.add(p.asset.id)),
      child: Stack(fit: StackFit.expand, children: [
        FutureBuilder<Uint8List?>(
          future: _thumb(p.asset),
          builder: (_, s) => s.data == null
              ? Container(color: Colors.black12)
              : Image.memory(s.data!, fit: BoxFit.cover, gaplessPlayback: true),
        ),
        if (sel) Container(color: Colors.red.withValues(alpha: 0.35)),
        Positioned(
          top: 4,
          right: 4,
          child: Icon(sel ? Icons.delete : Icons.circle_outlined,
              color: sel ? Colors.white : Colors.white70, size: 22),
        ),
        if (best)
          Positioned(
            left: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
              child: const Text('Ramro', style: TextStyle(color: Colors.white, fontSize: 11)),
            ),
          ),
      ]),
    );
  }

  /// Lazy grid: screen ma dekhine photo matra load hunchha
  Widget _grid(List<PhotoInfo> photos, {bool markBest = false, EdgeInsets pad = EdgeInsets.zero}) =>
      SliverPadding(
        padding: pad,
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, mainAxisSpacing: 3, crossAxisSpacing: 3),
          delegate: SliverChildBuilderDelegate(
            (_, i) => _tile(photos[i], best: markBest && i == 0),
            childCount: photos.length,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final groups = _groups;
    return Scaffold(
      appBar: AppBar(title: const Text('Photo Safa')),
      bottomNavigationBar: _selected.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.red, minimumSize: const Size.fromHeight(52)),
                  onPressed: _delete,
                  icon: const Icon(Icons.delete),
                  label: Text('${_selected.length} ota photo falnus'),
                ),
              ),
            ),
      body: _scanning
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  CircularProgressIndicator(value: _total == 0 ? null : _done / _total),
                  const SizedBox(height: 16),
                  Text(_grouping ? 'Milto julto photo milaudai...' : 'Photo jaanch gardai... $_done / $_total'),
                ]),
              ),
            )
          : groups == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.photo_library, size: 72, color: cs.primary),
                      const SizedBox(height: 12),
                      const Text(
                        'Duplicate, milto julto, screenshot ra dhamilo photo khojera phone ma thau khali garnus.',
                        textAlign: TextAlign.center,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
                      ],
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _scan,
                        icon: const Icon(Icons.search),
                        label: const Text('Photo scan garnus'),
                      ),
                      const SizedBox(height: 8),
                      const Text('Sabai jaanch phone bhitrai hunchha, photo kahi pathaidaina.',
                          style: TextStyle(fontSize: 12), textAlign: TextAlign.center),
                    ]),
                  ),
                )
              : groups.isEmpty
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.check_circle, size: 72, color: Colors.green),
                        const SizedBox(height: 12),
                        const Text('Nachahine photo bhetiyena!'),
                        TextButton(onPressed: _scan, child: const Text('Pheri scan garnus')),
                      ]),
                    )
                  : CustomScrollView(
                      slivers: [
                        for (final kind in const ['dup', 'similar', 'shot', 'blur'])
                          ..._section(kind, groups.where((g) => g.kind == kind).toList()),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 24),
                            child: Center(
                                child: TextButton(onPressed: _scan, child: const Text('Pheri scan garnus'))),
                          ),
                        ),
                      ],
                    ),
    );
  }

  List<Widget> _section(String kind, List<PhotoGroup> gs) {
    if (gs.isEmpty) return [];
    final all = gs.expand((g) => g.photos).toList();
    final multi = kind == 'dup' || kind == 'similar';
    return [
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 6),
        child: Row(children: [
          Expanded(
            child: Text('${_labels[kind]} (${all.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => setState(() {
              if (multi) {
                for (final g in gs) {
                  _selected.addAll(g.photos.skip(1).map((p) => p.asset.id));
                }
              } else {
                _selected.addAll(all.map((p) => p.asset.id));
              }
            }),
            child: const Text('Sabai chhannus'),
          ),
        ]),
      )),
      if (multi)
        for (final g in gs)
          _grid(g.photos, markBest: true, pad: const EdgeInsets.fromLTRB(8, 0, 8, 10))
      else
        _grid(all, pad: const EdgeInsets.symmetric(horizontal: 8)),
    ];
  }
}
