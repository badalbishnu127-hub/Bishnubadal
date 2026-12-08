import { useEffect, useState } from 'react';
import { onSnapshot, type DocumentReference, type Query } from 'firebase/firestore';
import { errMsg, type Doc } from './util';

/** Live query; re-subscribes when `key` changes. */
export function useQuery(build: () => Query | null, key: unknown[]) {
  const [state, setState] = useState<{ docs: Doc[]; loading: boolean; error: string | null }>({
    docs: [],
    loading: true,
    error: null,
  });
  useEffect(() => {
    const q = build();
    if (!q) return setState({ docs: [], loading: false, error: null });
    setState((s) => ({ ...s, loading: true }));
    return onSnapshot(
      q,
      (snap) => setState({ docs: snap.docs.map((d) => ({ id: d.id, ...d.data() })), loading: false, error: null }),
      (e) => setState({ docs: [], loading: false, error: errMsg(e) }),
    );
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, key);
  return state;
}

export function useDoc(ref: DocumentReference | null, key: unknown[]) {
  const [state, setState] = useState<{ doc: Doc | null; loading: boolean; error: string | null }>({
    doc: null,
    loading: true,
    error: null,
  });
  useEffect(() => {
    if (!ref) return setState({ doc: null, loading: false, error: null });
    return onSnapshot(
      ref,
      (s) => setState({ doc: s.exists() ? { id: s.id, ...s.data() } : null, loading: false, error: null }),
      (e) => setState({ doc: null, loading: false, error: errMsg(e) }),
    );
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, key);
  return state;
}
