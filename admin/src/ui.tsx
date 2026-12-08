import { useState, type ReactNode } from 'react';
import { errMsg, label } from './util';

export function Badge({ value, tone }: { value: unknown; tone?: string }) {
  const v = typeof value === 'string' ? value : '';
  const t =
    tone ??
    ({
      critical: 'red',
      medium: 'orange',
      normal: 'green',
      approved: 'green',
      completed: 'green',
      resolved: 'green',
      pending: 'orange',
      open: 'orange',
      in_review: 'orange',
      searching: 'orange',
      rejected: 'red',
      cancelled: 'grey',
      dismissed: 'grey',
      unsubmitted: 'grey',
    }[v] ?? 'navy');
  return <span className={`badge ${t}`}>{label(v)}</span>;
}

export function Loading() {
  return <div className="muted pad">Loading…</div>;
}

export function ErrorBox({ error }: { error: string | null }) {
  return error ? <div className="error">{error}</div> : null;
}

export function Empty({ text }: { text: string }) {
  return <div className="muted pad">{text}</div>;
}

export function Page({ title, actions, children }: { title: string; actions?: ReactNode; children: ReactNode }) {
  return (
    <section>
      <header className="page-head">
        <h1>{title}</h1>
        <div className="row">{actions}</div>
      </header>
      {children}
    </section>
  );
}

/** Button that runs an async action, disables itself while running and surfaces errors. */
export function ActionButton({
  onRun,
  children,
  kind = 'primary',
  confirm,
  disabled,
}: {
  onRun: () => Promise<unknown>;
  children: ReactNode;
  kind?: 'primary' | 'secondary' | 'danger';
  confirm?: string;
  disabled?: boolean;
}) {
  const [busy, setBusy] = useState(false);
  return (
    <button
      className={`btn ${kind}`}
      disabled={busy || disabled}
      onClick={async () => {
        if (confirm && !window.confirm(confirm)) return;
        setBusy(true);
        try {
          await onRun();
        } catch (e) {
          window.alert(errMsg(e));
        } finally {
          setBusy(false);
        }
      }}
    >
      {busy ? 'Working…' : children}
    </button>
  );
}

export function Field({ label: l, children }: { label: string; children: ReactNode }) {
  return (
    <label className="field">
      <span>{l}</span>
      {children}
    </label>
  );
}
