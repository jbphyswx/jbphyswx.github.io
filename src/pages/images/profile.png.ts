// The full-size photo, at /images/profile.png. Pages show smaller copies of it.
import { readFile } from 'node:fs/promises';
export const GET = async () =>
  new Response(await readFile('src/assets/profile.png'), { headers: { 'Content-Type': 'image/png' } });
