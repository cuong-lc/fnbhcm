// Báo Telegram cho GĐTT khi có góp ý câu hỏi Rành sản phẩm (bảng sp_notes)
import { createClient } from 'npm:@supabase/supabase-js@2';

const TOKEN = Deno.env.get('TELEGRAM_BOT_TOKEN') ?? '';
const sb = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);
const J = (o: unknown) => new Response(JSON.stringify(o), { headers: { 'content-type': 'application/json' } });

// Lấy tên ô và câu hỏi từ đề đang chạy trên web (mỗi câu nằm trên 1 dòng)
async function question(key: string, idx: number) {
  try {
    const t = await (await fetch('https://hcmhub.pages.dev/sp-data.js', { cache: 'no-store' })).text();
    const from = t.indexOf(`{"k":"${key}"`);
    if (from < 0) return { name: key, q: '' };
    const block = t.slice(from).split('\n');
    const name = block[0].match(/"n":"((?:\\.|[^"\\])*)"/)?.[1] ?? key;
    const q = block[idx + 1]?.match(/"q":"((?:\\.|[^"\\])*)"/)?.[1] ?? '';
    return { name, q: q ? JSON.parse(`"${q}"`) : '' };
  } catch (_) { return { name: key, q: '' }; }
}

Deno.serve(async (req) => {
  let b: any = {};
  try { b = await req.json(); } catch (_) {}
  const key = String(b.item_key ?? ''), idx = Number(b.q_idx), email = String(b.email ?? '');
  if (!TOKEN || !key || !Number.isInteger(idx) || !email) return J({ ok: false });
  const where = { item_key: key, q_idx: idx, email };
  const { data: n } = await sb.from('sp_notes').select('*').match(where).maybeSingle();
  if (!n || n.notified) return J({ ok: false, skip: true });
  const { data: s } = await sb.from('app_settings').select('value').eq('key', 'telegram_chat').maybeSingle();
  const chat = Deno.env.get('TELEGRAM_CHAT_ID') || s?.value;
  if (!chat) return J({ ok: false, error: 'no chat' });
  const { name, q } = await question(key, idx);
  const text = `📝 GÓP Ý CÂU HỎI RÀNH SẢN PHẨM\n\n👤 ${n.author || n.email}\n📦 ${name} · câu ${idx + 1}${q ? `\n❓ ${q}` : ''}\n\n${String(n.content).slice(0, 2000)}\n\nXem: https://hcmhub.pages.dev/san-pham?tab=4`;
  const r = await fetch(`https://api.telegram.org/bot${TOKEN}/sendMessage`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ chat_id: chat, text, disable_web_page_preview: true }) }).then((y) => y.json()).catch(() => null);
  if (r?.ok) await sb.from('sp_notes').update({ notified: true }).match(where);
  return J({ ok: !!r?.ok });
});
