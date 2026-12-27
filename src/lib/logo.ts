/** A resource's own logo, else its site's icon. */
export const logo = (r: any): string =>
  r.data.logo ?? `https://www.google.com/s2/favicons?domain=${new URL(r.data.link).hostname}&sz=128`;
