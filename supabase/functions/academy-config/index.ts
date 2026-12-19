// The only returned credential is the intentionally public client/anon key.
// This endpoint never returns service_role, database, or AI provider credentials.
const origin = 'https://kochman-k.github.io';
Deno.serve((req: Request) => {
  const headers = {'Access-Control-Allow-Origin':origin,'Access-Control-Allow-Methods':'GET, OPTIONS','Access-Control-Allow-Headers':'content-type','Content-Type':'application/json','Cache-Control':'no-store','Vary':'Origin'};
  if(req.method === 'OPTIONS') return new Response(null,{status:204,headers});
  if(req.method !== 'GET') return new Response('{}',{status:405,headers});
  const key = Deno.env.get('SUPABASE_ANON_KEY');
  if(!key) return new Response('{}',{status:503,headers});
  return new Response(JSON.stringify({key,aiEnabled:Deno.env.get('ACADEMY_AI_ENABLED')==='true' && Boolean(Deno.env.get('OPENAI_API_KEY'))}),{headers});
});
