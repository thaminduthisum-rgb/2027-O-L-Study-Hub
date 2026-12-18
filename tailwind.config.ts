import type { Config } from 'tailwindcss';
export default { content: ['./app/**/*.{ts,tsx}','./components/**/*.{ts,tsx}'], theme: { extend: { colors: { ink:'#24164b', purple:'#7652d6', lavender:'#eee9ff' }, boxShadow:{soft:'0 12px 40px rgba(56,35,105,.08)'} } }, plugins: [] } satisfies Config;
