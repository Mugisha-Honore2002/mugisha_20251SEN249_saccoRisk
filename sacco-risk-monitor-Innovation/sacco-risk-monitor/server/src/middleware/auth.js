import jwt from 'jsonwebtoken';
export function requireAuth(req,res,next){const token=(req.headers.authorization||'').replace(/^Bearer\s+/i,'');if(!token)return res.status(401).json({success:false,message:'Please sign in.'});try{req.user=jwt.verify(token,process.env.JWT_SECRET);next()}catch{return res.status(401).json({success:false,message:'Session expired. Please sign in again.'})}}
export function requireAdmin(req,res,next){if(req.user?.role!=='ADMIN')return res.status(403).json({success:false,message:'Administrator access required.'});next()}
