import {NextResponse} from 'next/server';
import {generateSmartTimetable} from '@/lib/scheduler';
export async function POST(req:Request){
 try{
  const body=await req.json();
  const fallback=()=>generateSmartTimetable({availableFrom:body.availableFrom||'16:00',availableTo:body.availableTo||'20:00',busy:Array.isArray(body.busy)?body.busy:[],subjects:Array.isArray(body.subjects)?body.subjects:[],sessionMinutes:Number(body.sessionMinutes)||30,breakMinutes:Number(body.breakMinutes)||5});
  const apiKey=process.env.AI_API_KEY;
  if(apiKey){
   const endpoint=process.env.AI_API_URL||'https://api.openai.com/v1/chat/completions';
   const response=await fetch(endpoint,{method:'POST',headers:{'Content-Type':'application/json','Authorization':`Bearer ${apiKey}`},body:JSON.stringify({model:'gpt-4o-mini',messages:[{role:'system',content:'Create a realistic student study timetable. Return only JSON array with subject,start,end,minutes,kind. Respect busy times, breaks and available hours.'},{role:'user',content:JSON.stringify(body)}],temperature:0.2}),cache:'no-store'});
   if(response.ok){const data=await response.json();const raw=data.choices?.[0]?.message?.content;try{return NextResponse.json({source:'ai',slots:JSON.parse(raw.replace(/```json|```/g,'').trim())})}catch{}}
  }
  return NextResponse.json({source:'smart-algorithm',slots:fallback()});
 }catch{return NextResponse.json({error:'Invalid timetable request'},{status:400})}
}
