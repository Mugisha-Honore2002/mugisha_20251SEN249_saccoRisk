import { useEffect, useState } from "react";
import { getReport } from "./services/api";

const TABS = ["Branch arrears", "Payment gaps", "Monthly lending", "Risk quartiles", "Sector share"];
const label = (s) => s.replaceAll("_", " ").toLowerCase();
const show = (v) => v === null ? "—" : typeof v === "number" ? v.toLocaleString()
  : /^\d{4}-\d\d-\d\dT/.test(v) ? new Date(v).toLocaleDateString() : v;
const cell = { padding: "10px 14px", borderBottom: "1px solid #e6eaf0", textAlign: "left", whiteSpace: "nowrap" };

export default function Reports() {
  const [id, setId] = useState(1);
  const [state, setState] = useState({ loading: true });

  useEffect(() => {
    let live = true;
    setState({ loading: true });
    getReport(id)
      .then((data) => live && setState({ data }))
      .catch((e) => live && setState({ error: e.message }));
    return () => { live = false; };
  }, [id]);

  const { data, error, loading } = state;
  return (
    <>
      <div className="welcome-row"><div>
        <div className="eyebrow">INSIGHTS</div><h1>Reports</h1>
        <p>{data?.question || "Portfolio analytics from Oracle window functions."}</p>
      </div></div>
      <div style={{ display: "flex", gap: 8, flexWrap: "wrap", marginBottom: 16 }}>
        {TABS.map((t, i) => (
          <button key={t} onClick={() => setId(i + 1)} style={{ padding: "8px 14px", borderRadius: 8, border: "1px solid #0f6e7c", background: id === i + 1 ? "#0f6e7c" : "#fff", color: id === i + 1 ? "#fff" : "#0f6e7c", cursor: "pointer" }}>{t}</button>
        ))}
      </div>
      <section className="panel" style={{ overflowX: "auto" }}>
        {loading && <p style={cell}>Loading report…</p>}
        {error && <p style={{ ...cell, color: "#9e2a2b" }}>{error}</p>}
        {data && (data.rows.length === 0 ? <p style={cell}>No rows for this report.</p> :
          <table style={{ width: "100%", borderCollapse: "collapse", fontSize: 13 }}>
            <thead><tr>{data.columns.map((c) => <th key={c} style={{ ...cell, textTransform: "capitalize" }}>{label(c)}</th>)}</tr></thead>
            <tbody>{data.rows.map((r, i) => <tr key={i}>{data.columns.map((c) => <td key={c} style={cell}>{show(r[c])}</td>)}</tr>)}</tbody>
          </table>)}
      </section>
    </>
  );
}
