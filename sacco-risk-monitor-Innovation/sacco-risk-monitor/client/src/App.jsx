import { useEffect, useMemo, useState } from "react";
import {
  Activity, AlertTriangle, ArrowDownRight, ArrowUpRight, Banknote,
  Bell, BookOpen, BriefcaseBusiness, Building2, ChevronDown, CircleHelp,
  CreditCard, Download, FileBarChart, Gauge, LayoutDashboard, Menu,
  Search, Settings, ShieldCheck, Users, Wallet, X
} from "lucide-react";
import { getDashboard, getRows, getHealth, login, register, saveSession, clearSession, getToken, createRow, updateRow, deleteRow } from "./services/api";

const nav = [
  { section: "WORKSPACE", items: [
    ["Overview", "dashboard", LayoutDashboard],
    ["Members", "members", Users],
    ["Loans", "loans", BriefcaseBusiness],
    ["Repayments", "repayments", Wallet],
    ["Risk assessments", "riskAssessments", ShieldCheck],
    ["Arrears alerts", "arrearsAlerts", AlertTriangle],
  ]},
  { section: "MANAGEMENT", items: [
    ["Branches", "branches", Building2],
    ["Loan products", "products", CreditCard],
    ["Reports", "reports", FileBarChart],
  ]}
];

const fmt = (n) => Number(n || 0).toLocaleString();
const titleCase = (s) => s.replaceAll("_", " ").toLowerCase().replace(/\\b\\w/g, c => c.toUpperCase());

function Sidebar({ page, setPage, open, setOpen }) {
  return <aside className={`sidebar ${open ? "sidebar-open" : ""}`}>
    <div className="brand"><div className="brand-mark"><Activity size={22}/></div><div><b>SACCO<span>Monitor</span></b><small>MICROFINANCE PLATFORM</small></div><button className="mobile-close" onClick={() => setOpen(false)}><X/></button></div>
    {nav.map(group => <div className="nav-group" key={group.section}><p>{group.section}</p>{group.items.map(([label,key,Icon]) => <button key={key} className={`nav-link ${page===key?"active":""}`} onClick={() => {setPage(key);setOpen(false)}}><Icon size={18}/><span>{label}</span>{key==="arrearsAlerts" && <i className="nav-dot"/>}</button>)}</div>)}
    <div className="sidebar-bottom"><div className="help-card"><div className="help-icon"><CircleHelp size={17}/></div><b>Need assistance?</b><span>Contact your system administrator.</span></div><div className="profile"><div className="avatar">MH</div><div><b>System Admin</b><small>Administrator</small></div><ChevronDown size={16}/></div></div>
  </aside>;
}

function Header({ page, setMobileOpen, online, onLogout, user }) {
  const label = [...nav.flatMap(g=>g.items)].find(x=>x[1]===page)?.[0] || "Reports";
  return <header className="topbar"><div className="crumb"><button className="hamburger" onClick={()=>setMobileOpen(true)}><Menu/></button><span>Workspace</span><b>/</b><strong>{label}</strong></div><div className="top-actions"><span className={`connection ${online?"online":"offline"}`}><i/>{online?"Database connected":"Database offline"}</span><button className="icon-btn" title="Notifications"><Bell size={19}/><i/></button><button className="top-avatar" title="Sign out" onClick={onLogout}>{user?.username?.slice(0,2).toUpperCase()||"U"}</button></div></header>;
}

function StatCard({label,value,sub,icon:Icon,kind="blue"}) {
  return <div className="stat-card"><div className="stat-top"><span>{label}</span><div className={`stat-icon ${kind}`}><Icon size={19}/></div></div><div className="stat-value">{value===null?"—":fmt(value)}</div><div className="stat-foot"><span className="stat-neutral">{sub}</span></div></div>;
}

function Dashboard({counts, loading, error, setPage}) {
  const cards = [
    ["Registered members",counts?.members, "Member records",Users,"blue"],
    ["Total loans",counts?.loans, "Loan portfolio records",BriefcaseBusiness,"violet"],
    ["Repayments",counts?.repayments, "Payment records",Banknote,"green"],
    ["Risk assessments",counts?.riskAssessments, "Assessment records",ShieldCheck,"amber"],
  ];
  return <><div className="welcome-row"><div><div className="eyebrow">SACCO OPERATIONS</div><h1>Good day, Administrator <span>✦</span></h1><p>Here is what's happening across your micro-loan portfolio.</p></div><div className="date-pill"><Activity size={15}/> Live database overview</div></div>
    {error && <div className="alert error"><AlertTriangle size={18}/>{error}</div>}
    <div className="stats-grid">{cards.map(c=><StatCard key={c[0]} label={c[0]} value={loading?null:c[1]} sub={c[2]} icon={c[3]} kind={c[4]}/>)}</div>
    <div className="content-grid"><section className="panel portfolio-panel"><div className="panel-heading"><div><h2>Portfolio snapshot</h2><p>Live record counts from your Oracle database</p></div><span className="live-label"><i/> LIVE</span></div>
      <div className="snapshot-list">{[
        ["Members",counts?.members,Users],["Loans",counts?.loans,BriefcaseBusiness],["Repayment schedules",counts?.schedules,BookOpen],["Repayments",counts?.repayments,Banknote],["Arrears alerts",counts?.arrearsAlerts,AlertTriangle]
      ].map(([label,value,Icon])=><div className="snapshot-row" key={label}><div className="snapshot-label"><div className="mini-icon"><Icon size={16}/></div>{label}</div><b>{loading?"—":fmt(value)}</b></div>)}</div>
      <div className="panel-note"><ShieldCheck size={16}/> Figures are read directly from your project tables.</div>
    </section><section className="panel quick-panel"><div className="panel-heading"><div><h2>Quick access</h2><p>Open a workspace module</p></div></div><div className="quick-links">
      {[["Members","members",Users],["Loan portfolio","loans",BriefcaseBusiness],["Record review","repayments",Wallet],["Risk monitoring","riskAssessments",Gauge],["Arrears alerts","arrearsAlerts",AlertTriangle]].map(([name,key,Icon])=><button key={key} onClick={()=>setPage(key)}><span className="quick-icon"><Icon size={18}/></span><b>{name}</b><span className="quick-arrow">↗</span></button>)}
    </div></section></div>
    <section className="panel info-panel"><div className="info-symbol"><ShieldCheck size={22}/></div><div><b>Connected to your SACCO Oracle project</b><p>This dashboard reads from the tables created for your database assignment. Loan approval, repayment posting and risk scoring actions will be connected to your exact PL/SQL signatures after those definitions are confirmed.</p></div></section>
  </>;
}

function DataPage({page}) {
  const config = {
    members:["Members","MEMBER records","members"], loans:["Loans","Loan portfolio records","loans"],
    repayments:["Repayments","Repayment transaction records","repayments"],
    riskAssessments:["Risk assessments","Borrower risk records","riskAssessments"],
    arrearsAlerts:["Arrears alerts","Overdue loan alert records","arrearsAlerts"],
    branches:["Branches","SACCO branch records","branches"], products:["Loan products","Available loan product records","products"]
  }[page];
  const [rows,setRows]=useState([]),[loading,setLoading]=useState(true),[error,setError]=useState(""),[search,setSearch]=useState("");
  const [keys,setKeys]=useState([]); const [refresh,setRefresh]=useState(0); const [busy,setBusy]=useState(false);
  useEffect(()=>{let alive=true;setLoading(true);setError("");getRows(config[2]).then(d=>{if(alive){setRows(d.rows||[]);setKeys(d.keys||[])}}).catch(e=>{if(alive)setError(e.message)}).finally(()=>{if(alive)setLoading(false)});return()=>{alive=false}},[config[2],refresh]);
  const columns=useMemo(()=>rows.length?Object.keys(rows[0]):[],[rows]);
  const filtered=useMemo(()=>rows.filter(row=>Object.values(row).some(v=>String(v??"").toLowerCase().includes(search.toLowerCase()))),[rows,search]);
  return <><div className="welcome-row"><div><div className="eyebrow">DATA MANAGEMENT</div><h1>{config[0]}</h1><p>{config[1]}</p></div><div className="date-pill"><Activity size={15}/> Oracle data</div></div>
    <section className="panel table-panel"><div className="table-toolbar"><div><h2>{config[0]} directory</h2><p>{loading?"Loading records…":`${filtered.length} records shown`}</p></div><div className="table-tools">{<button className="auth-submit" disabled={busy} onClick={async()=>{const values={};for(const c of columns){const v=window.prompt(`Value for ${c} (leave blank to omit)`);if(v!==null&&v!=="")values[c]=v;}if(!Object.keys(values).length)return;try{setBusy(true);await createRow(config[2],values);setRefresh(x=>x+1)}catch(e){alert(e.message)}finally{setBusy(false)}}}>＋ Add record</button>}<div className="search-box"><Search size={16}/><input placeholder="Search records..." value={search} onChange={e=>setSearch(e.target.value)}/></div></div></div>
    {error?<div className="empty-state"><AlertTriangle size={26}/><b>Could not load records</b><span>{error}</span></div>:loading?<div className="empty-state">Loading Oracle records…</div>:!rows.length?<div className="empty-state">No records were returned from this table.</div>:<div className="table-scroll"><table><thead><tr>{columns.map(c=><th key={c}>{titleCase(c)}</th>)}<th>Actions</th></tr></thead><tbody>{filtered.map((r,i)=><tr key={i}>{columns.map(c=><td key={c}>{r[c]===null?"—":String(r[c])}</td>)}<td><button onClick={async()=>{if(!keys.length){alert("No primary key found; editing is unavailable.");return}const id=r[keys[0]];const values={};for(const c of columns){if(keys.includes(c))continue;const v=window.prompt(`New value for ${c}`,r[c]??"");if(v!==null&&v!==String(r[c]??""))values[c]=v;}if(!Object.keys(values).length)return;try{await updateRow(config[2],id,values);setRefresh(x=>x+1)}catch(e){alert(e.message)}}}>Edit</button> <button onClick={async()=>{if(!window.confirm("Delete this record?"))return;if(!keys.length){alert("No primary key found; deletion is unavailable.");return}try{await deleteRow(config[2],r[keys[0]]) ;setRefresh(x=>x+1)}catch(e){alert(e.message)}}}>Delete</button></td></tr>)}</tbody></table></div>}
    </section></>;
}

function Workspace({onLogout,user}){
  const [page,setPage]=useState("dashboard"),[mobileOpen,setMobileOpen]=useState(false),[counts,setCounts]=useState(null),[loading,setLoading]=useState(true),[error,setError]=useState(""),[online,setOnline]=useState(false);
  useEffect(()=>{let alive=true;Promise.all([getDashboard(),getHealth()]).then(([d])=>{if(alive){setCounts(d.counts);setOnline(true)}}).catch(e=>{if(alive){setError(e.message);setOnline(false)}}).finally(()=>{if(alive)setLoading(false)});return()=>{alive=false}},[]);
  return <div className="app-shell"><Sidebar page={page} setPage={setPage} open={mobileOpen} setOpen={setMobileOpen}/>{mobileOpen&&<button className="mobile-overlay" onClick={()=>setMobileOpen(false)} aria-label="Close menu"/>}<main className="main-area"><Header
  page={page}
  setMobileOpen={setMobileOpen}
  online={online}
  onLogout={onLogout}
  user={user}
/><div className="page-content">{page==="dashboard"?<Dashboard counts={counts} loading={loading} error={error} setPage={setPage}/>:page==="reports"?<div className="welcome-row"><div><div className="eyebrow">INSIGHTS</div><h1>Reports</h1><p>Analytics and portfolio reporting will be connected to your five Oracle window-function queries.</p></div></div>:<DataPage key={page} page={page}/>}<footer>© 2026 SACCO Micro-Loan & Risk Monitor <span>Secure internal workspace</span></footer></div></main></div>;
}

function AuthScreen({onSuccess}) {
 const [mode,setMode]=useState('login'),[username,setUsername]=useState(''),[password,setPassword]=useState(''),[role,setRole]=useState('SUPERVISOR'),[code,setCode]=useState(''),[error,setError]=useState(''),[busy,setBusy]=useState(false);
 async function submit(e){e.preventDefault();setError('');setBusy(true);try{const d=mode==='login'?await login(username,password):await register(username,password,role,code);saveSession(d);onSuccess(d.user)}catch(x){setError(x.message)}finally{setBusy(false)}}
 return <div className="auth-screen"><form className="auth-card" onSubmit={submit}><div className="brand-mark"><Activity size={24}/></div><div className="eyebrow">SACCO RISK MONITOR</div><h1>{mode==='login'?'Welcome back':'Create account'}</h1><p>{mode==='login'?'Sign in to your secure workspace.':'Registration is limited to one admin and two supervisors.'}</p>{error&&<div className="alert error">{error}</div>}<label>Username</label><input required minLength={3} value={username} onChange={e=>setUsername(e.target.value)} placeholder="Enter username"/><label>Password</label><input required type="password" minLength={mode==='register'?10:1} value={password} onChange={e=>setPassword(e.target.value)} placeholder="Enter password"/>{mode==='register'&&<><label>Account role</label><select value={role} onChange={e=>setRole(e.target.value)}><option value="SUPERVISOR">Supervisor</option><option value="ADMIN">Administrator</option></select><label>Registration code</label><input required value={code} onChange={e=>setCode(e.target.value)} placeholder="Provided by system owner"/></>}<button className="auth-submit" disabled={busy}>{busy?'Please wait…':mode==='login'?'Sign in':'Sign up'}</button><button type="button" className="auth-switch" onClick={()=>{setMode(mode==='login'?'register':'login');setError('')}}>{mode==='login'?"Need an account? Sign up":"Already registered? Sign in"}</button></form></div>
}
export default function App(){const [user,setUser]=useState(()=>{try{return JSON.parse(localStorage.getItem('sacco_user')||'null')}catch{return null}});const logout=()=>{clearSession();setUser(null)};return user&&getToken()?<Workspace user={user} onLogout={logout}/>:<AuthScreen onSuccess={setUser}/>}
