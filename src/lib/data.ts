import { parse } from 'yaml';
import siteYml from '../data/site.yml?raw';
import homeYml from '../data/home.yml?raw';
import cvYml from '../data/cv.yml?raw';
import moreYml from '../data/software_more.yml?raw';
import metricsYml from '../data/gcp_sprint_metrics.yml?raw';

type Link = { title: string; url: string; icon?: string };
type CvEntry = { title: string; date: string; org: string; detail?: string };

export const site: {
  title: string; name: string; description: string; bio: string; location: string; employer: string;
  scholar: string; analytics: string; social: Link[]; nav: Link[]; sidebar: Link[];
} = parse(siteYml);

export const home: {
  about: string; interests: string[]; lately: string; updates: { date: string; title: string; text: string }[];
} = parse(homeYml);

export const cv: { pdf: string; education: CvEntry[]; experience: CvEntry[]; skills: string[]; service: string[] } = parse(cvYml);

export const softwareMore: { title: string; category: string; excerpt: string; repo: string; docs?: string }[] = parse(moreYml);

export const metrics = parse(metricsYml);
