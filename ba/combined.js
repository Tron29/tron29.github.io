(() => {
  const contents = document.querySelector('.contents');
  const toggle = document.querySelector('#index-toggle');
  const label = toggle.querySelector('.current-label');
  const index = document.querySelector('#index');
  const compact = matchMedia('(width < 560px)');
  const sections = [...index.querySelectorAll('a[href^="#"]')].map(link => ({
    link, target: document.querySelector(link.hash)
  }));

  function setExpanded(open) {
    if (toggle.getAttribute('aria-expanded') === String(open)) return;
    index.classList.toggle('expanded', open);
    toggle.setAttribute('aria-expanded', String(open));
    if (open) {
      // The toggle can sit at the lower edge of the hero before it sticks.
      if (index.getBoundingClientRect().bottom > innerHeight) {
        window.scrollBy({top:contents.getBoundingClientRect().top, behavior:'instant'});
      }
      index.querySelector('a').focus({preventScroll:true});
    }
  }

  toggle.addEventListener('click', () => setExpanded(!index.classList.contains('expanded')));
  index.addEventListener('click', event => {
    if (event.target.closest('a')) setExpanded(false);
  });
  contents.addEventListener('keydown', event => {
    if (event.key === 'Escape' && index.classList.contains('expanded')) {
      setExpanded(false);
      toggle.focus({preventScroll:true});
    }
  });
  function closeOutside(event) {
    if (!contents.contains(event.target)) setExpanded(false);
  }
  document.addEventListener('focusin', closeOutside);
  document.addEventListener('pointerdown', closeOutside);
  compact.addEventListener('change', () => setExpanded(false));
  contents.classList.add('reader-ready');

  let active;
  let queued = false;
  function highlight() {
    queued = false;
    const line = Math.max(100, innerHeight * 0.22);
    const atEnd = scrollY + innerHeight >= document.documentElement.scrollHeight - 2;
    let current = sections[0];
    for (const item of sections) {
      if (item.target.getBoundingClientRect().top > line) break;
      current = item;
    }
    if (atEnd) {
      // The final two anchors can share a scroll position on tall screens.
      const anchor = location.hash === '#research' ? '#research' : '#contact';
      current = sections.find(item => item.link.hash === anchor);
    }
    const next = current.link;
    if (active === next) return;
    active?.removeAttribute('aria-current');
    active = next;
    active.setAttribute('aria-current', 'location');
    label.textContent = active.textContent.trim();
    toggle.setAttribute('aria-label', 'On this page, ' + label.textContent);
    // On short screens keep the active link in view without moving the page.
    if (!compact.matches && contents.scrollHeight > contents.clientHeight &&
        !contents.matches(':hover, :focus-within')) {
      const linkBox = active.getBoundingClientRect();
      const panel = contents.getBoundingClientRect();
      if (linkBox.bottom > panel.bottom) contents.scrollTop += linkBox.bottom - panel.bottom;
      if (linkBox.top < panel.top) contents.scrollTop -= panel.top - linkBox.top;
    }
  }
  function scheduleHighlight() {
    if (!queued) requestAnimationFrame(highlight);
    queued = true;
  }
  for (const event of ['scroll', 'resize', 'hashchange', 'load']) {
    window.addEventListener(event, scheduleHighlight, {passive: true});
  }
  new ResizeObserver(scheduleHighlight).observe(document.querySelector('.reading-column'));
  highlight();
})();
