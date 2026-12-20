import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../widgets.dart';

/// Sikne content: problem, hook/presentation, chahine kura, bhavishya.
/// Naya content thapna yaha ko list ma thapnus.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key, required this.state});
  final AppState state;

  static const problems = [
    ('Kharab / khali data', 'Garbage in, garbage out. Khali value, typo, galat unit.', 'Clean garnus, median le bharnus, outlier jaachnus.'),
    ('Overfitting', 'Train 99%, test 70% — model le ratyo, sikena.', 'Simple model, max depth ghataunus, cross-validation, badhi data.'),
    ('Underfitting', 'Train mai kharab — model dherai simple.', 'Badhi feature, Random Forest / XGBoost.'),
    ('Data leakage', 'Test ko jankari train ma chhiryo, score jhutho ramro.', 'Pahila split, ani matra scale/impute (Pipeline).'),
    ('Imbalanced data', '99% normal, 1% fraud — "sabai normal" bhanda pani 99%!', 'Precision, recall, F1 hernus; class weight; SMOTE.'),
    ('Sano data', '100 row ma ML bharpardo hudaina.', 'Badhi data, simple model, augmentation.'),
    ('Bias', 'Ekai samuha ko data → anyayi model.', 'Sabai samuha ko data, fairness check.'),
    ('Scaling nagarnu', 'Thulo number wala column le dominate garchha.', 'StandardScaler (yo app le aafai garchha).'),
    ('Galat metric', 'Regression ma accuracy hernu arthahin.', 'Regression → R², MAE; Classification → accuracy, F1.'),
    ('Drift', 'Samaya sangai data badalinchha, model purano.', 'Monitoring ra naya data le retrain.'),
  ];

  static const hooks = [
    ('"Tapai ko ghar ko mol 5 second ma — dalal bina."', 'Problem + speed hook'),
    ('"Yo model le 100 ma 91 student ko result pahilai thaha payo."', 'Sajilo number hook'),
    ('"2,000 row data ma lukeko euta kura bhetiyo..."', 'Curiosity hook'),
    ('"Sadhai yo galti garnuhunchha? Data le arkai bhanchha."', 'Myth-busting hook'),
    ('Before / after', 'Pahila manual 3 ghanta → aba AI le 3 second'),
    ('Live demo pahila', 'Slide bhanda pahila app chalayera dekhaunus'),
  ];

  static const story = [
    ('Problem', 'Manchhe ko dukha — "ghar ko mol thaha hudaina".'),
    ('Data', 'Kaha bata, kati row, kun column.'),
    ('Insight', '1 chart: "area badhda mol sabai bhanda badhi badhchha".'),
    ('Result', 'Sajilo bhasa: "100 ma 91 choti sahi".'),
    ('Live demo', 'Yahi app ma predict garera dekhaunus.'),
    ('Limitation + next', 'Imandar: data sano, aba aru city thapne.'),
  ];

  static const tools = [
    ('Skill', 'Python, statistics, probability, linear algebra, SQL, data cleaning, visualization'),
    ('Library', 'pandas, numpy, matplotlib, seaborn, scikit-learn, XGBoost, TensorFlow / PyTorch'),
    ('Tool', 'Jupyter / Google Colab (free GPU), VS Code, Git + GitHub, Kaggle'),
    ('App / deploy', 'Flutter (yo app), Streamlit, FastAPI, Firebase, Docker'),
    ('AI / LLM', 'Claude / OpenAI API, Hugging Face, LangChain, RAG, vector database'),
  ];

  static const future = [
    ('AI assistant', 'Data bare prashna sodhnus, LLM le Nepali ma bujhauchha (backend /explain ready chha).'),
    ('Deep learning', 'Image, voice, text model — server (backend/) ma thapna milchha.'),
    ('On-device AI', 'TFLite / ONNX model phone mai offline chalauna.'),
    ('Naya platform', 'Flutter le iOS, Android, web, Windows, Mac, Linux; bhavishya ma watch, TV, car screen samma.'),
    ('Cloud sync', 'Firebase ma project ra model save, team sanga share.'),
    ('AutoML', 'Sabai algorithm aafai try garera best chhanne.'),
  ];

  Widget _section(BuildContext c, String title, List<Widget> kids) => Card(
        child: ExpansionTile(
          initiallyExpanded: true,
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: kids,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = state;
    final t = Theme.of(context).textTheme;
    return AppPage(children: [
      Heading(s.tr('Sikne kura', 'Learn')),
      _section(context, s.tr('Data Science ko 6 step', '6 steps of data science'), [
        for (final st in const [
          '1. Data collect — CSV, Excel, database, API, survey',
          '2. Clean — khali, galat, duplicate hatau',
          '3. EDA — chart le pattern khoj',
          '4. Model — ML algorithm train',
          '5. Evaluate — test data ma accuracy / error',
          '6. Present & deploy — story bhana, app/API banau',
        ])
          ListTile(dense: true, title: Text(st)),
      ]),
      _section(context, s.tr('K le problem hunchha — ra solution', 'Common problems & fixes'), [
        for (final p in problems)
          ListTile(
            title: Text(p.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${p.$2}\nFix: ${p.$3}'),
            isThreeLine: true,
          ),
      ]),
      _section(context, s.tr('Hook — pahilo 10 second', 'Hooks — first 10 seconds'), [
        for (final h in hooks)
          ListTile(title: Text(h.$1, style: t.titleMedium), subtitle: Text(h.$2)),
      ]),
      _section(context, s.tr('Presentation ko story', 'Presentation story'), [
        for (var i = 0; i < story.length; i++)
          ListTile(
            leading: CircleAvatar(child: Text('${i + 1}')),
            title: Text(story[i].$1),
            subtitle: Text(story[i].$2),
          ),
      ]),
      _section(context, s.tr('K k chahinchha', 'What you need'), [
        for (final x in tools) ListTile(title: Text(x.$1), subtitle: Text(x.$2)),
      ]),
      _section(context, s.tr('Bhavishya ma k aauna sakchha (app ready chha)', 'Future-ready'), [
        for (final x in future) ListTile(leading: const Icon(Icons.rocket_launch_outlined), title: Text(x.$1), subtitle: Text(x.$2)),
      ]),
    ]);
  }
}
