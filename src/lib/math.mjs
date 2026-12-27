// Turns $…$ and $$…$$ in Markdown into typeset math at build time.
import katex from 'katex';

const html = (tex, displayMode) => {
  const out = katex.renderToString(tex, { displayMode, throwOnError: true });
  return { type: 'html', value: displayMode ? `<span class="equation">${out}</span>` : out };
};

export const math = {
  name: 'math',
  math: (node, ctx) => ctx.replaceNode(node, html(node.value, true)),
  // $$…$$ alone in its paragraph is a displayed equation; inside a sentence it is inline.
  inlineMath: (node, ctx) => {
    const parent = ctx.parent(node);
    ctx.replaceNode(node, html(node.value, parent.type === 'paragraph' && parent.children.length === 1));
  },
};
