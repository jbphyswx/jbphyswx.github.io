import { siteMap } from '../lib/content';
export const GET = () => Response.json(siteMap.flatMap((g) => g.pages));
