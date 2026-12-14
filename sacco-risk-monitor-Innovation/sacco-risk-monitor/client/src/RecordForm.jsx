import { useEffect, useRef, useState } from "react";
import { X } from "lucide-react";

const isLong = (name, value) => /TEXT|DESCRIPTION|PURPOSE|NOTES|REASON|MESSAGE/i.test(name) || value.length > 40;

// row = null means "add a new record"
export default function RecordForm({ title, row, columns, keys, label, onSave, onClose }) {
  const editing = row !== null;
  const readOnly = editing && !keys.length;
  const initial = Object.fromEntries(columns.map(c => [c, String(row?.[c] ?? "")]));
  const [values, setValues] = useState(initial);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const ref = useRef(null);

  useEffect(() => { if (!ref.current.open) ref.current.showModal(); }, []);

  async function submit(e) {
    e.preventDefault();
    // Editing sends only changed fields; adding sends only filled fields.
    const changed = Object.fromEntries(Object.entries(values).filter(([c, v]) =>
      editing ? !keys.includes(c) && v !== initial[c] : v !== ""));
    if (!Object.keys(changed).length) {
      setError(editing ? "Change at least one field before saving." : "Fill in at least one field.");
      return;
    }
    setBusy(true); setError("");
    try { await onSave(changed); onClose(); }
    catch (x) { setError(x.message); setBusy(false); }
  }

  return <dialog ref={ref} className="record-dialog" onCancel={e => { e.preventDefault(); if (!busy) onClose(); }}>
    <form onSubmit={submit}>
      <div className="record-head">
        <h2>{editing ? "Edit" : "Add"} {title.toLowerCase()} record</h2>
        <button type="button" onClick={onClose} disabled={busy} aria-label="Close"><X size={18}/></button>
      </div>
      <div className="record-fields">
        {columns.map(c => {
          const long = isLong(c, initial[c]);
          const Field = long ? "textarea" : "input";
          const locked = readOnly || (editing && keys.includes(c));
          return <label key={c} className={long ? "wide" : ""}>
            <span>{label(c)}{keys.includes(c) && <small>{editing ? "ID, can't be changed" : "ID, leave blank if automatic"}</small>}</span>
            <Field value={values[c]} readOnly={locked} rows={long ? 3 : undefined}
              onChange={e => setValues(v => ({ ...v, [c]: e.target.value }))}/>
          </label>;
        })}
      </div>
      {readOnly && <div className="alert error">This table has no primary key, so records can only be viewed.</div>}
      {error && <div className="alert error" role="alert">{error}</div>}
      <div className="record-actions">
        <button type="button" onClick={onClose} disabled={busy}>Cancel</button>
        {!readOnly && <button className="primary" disabled={busy}>{busy ? "Saving…" : editing ? "Save changes" : "Add record"}</button>}
      </div>
    </form>
  </dialog>;
}