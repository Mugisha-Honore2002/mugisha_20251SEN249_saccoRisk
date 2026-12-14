const API=import.meta.env.VITE_API_URL||'http://localhost:5000/api';
export const getToken=()=>localStorage.getItem('sacco_token');
export const saveSession=d=>{localStorage.setItem('sacco_token',d.token);localStorage.setItem('sacco_user',JSON.stringify(d.user))};
export const clearSession=()=>{localStorage.removeItem('sacco_token');localStorage.removeItem('sacco_user')};
async function request(path,{method='GET',body}={}){const headers={'Content-Type':'application/json'};if(getToken())headers.Authorization=`Bearer ${getToken()}`;const response=await fetch(`${API}${path}`,{method,headers,body:body?JSON.stringify(body):undefined});const data=await response.json();if(!response.ok||!data.success)throw new Error(data.message||'Request failed');return data}
export const login=(username,password)=>request('/auth/login',{method:'POST',body:{username,password}});
export const register=(username,password,role,signupCode)=>request('/auth/register',{method:'POST',body:{username,password,role,signupCode}});
export const getDashboard=()=>request('/dashboard');export const getRows=name=>request(`/data/${name}?limit=200`);export const getHealth=()=>request('/health');
export const createRow=(name,body)=>request(`/data/${name}`,{method:'POST',body});
export const updateRow=(name,id,body)=>request(`/data/${name}/${encodeURIComponent(id)}`,{method:'PUT',body});
export const deleteRow=(name,id)=>request(`/data/${name}/${encodeURIComponent(id)}`,{method:'DELETE'});

export const getReport=id=>request(`/reports/${id}`);
