// Keep each event's photos together. The links also work without JavaScript.
(() => {
  const viewer = document.createElement('dialog');
  if (typeof viewer.showModal !== 'function') return;
  viewer.id = 'photo-viewer';
  viewer.innerHTML = `
    <section class="photo-frame">
      <img alt="" hidden>
      <p role="status"></p>
      <button type="button" hidden>Retry</button>
    </section>
    <div>
      <button type="button" aria-label="Previous photo">←</button>
      <span aria-live="polite"></span>
      <button type="button" aria-label="Next photo">→</button>
      <button type="button" autofocus>Close</button>
    </div>`;
  document.body.append(viewer);
  const [retry, previous, next, close] = viewer.querySelectorAll('button');
  let image = viewer.querySelector('img');
  const status = viewer.querySelector('[role="status"]');
  const counter = viewer.querySelector('span');
  let photos = [];
  let current = 0;

  // A slow response must not replace a newer selection or reopen a closed photo.
  let request = 0;
  async function show(index) {
    const id = ++request;
    current = (index + photos.length) % photos.length;
    const photo = photos[current];
    const nextImage = new Image();
    nextImage.alt = photo.querySelector('img').alt;
    if (retry === document.activeElement) close.focus();
    retry.hidden = true;
    image.hidden = true;
    counter.textContent = '';
    status.textContent = 'Loading photo…';
    nextImage.src = photo.href;
    try {
      await nextImage.decode();
    } catch {
      if (id !== request) return;
      status.textContent = `Couldn’t load this photo. ${nextImage.alt}`;
      retry.hidden = false;
      return;
    }
    if (id !== request) return;
    image.replaceWith(nextImage);
    image = nextImage;
    status.textContent = '';
    counter.textContent = photos.length > 1 ? `${current + 1} of ${photos.length}` : '';
  }

  retry.onclick = () => show(current);
  viewer.addEventListener('close', () => { request++; });

  document.querySelectorAll('[data-gallery]').forEach(group => {
    const links = [...group.querySelectorAll('a')];
    links.forEach((link, index) => {
      link.setAttribute('aria-haspopup', 'dialog');
      link.addEventListener('click', event => {
        if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
        event.preventDefault();
        photos = links;
        previous.hidden = next.hidden = photos.length < 2;
        viewer.setAttribute('aria-label', group.dataset.gallery);
        show(index);
        viewer.showModal();
      });
    });
  });
  previous.onclick = () => show(current - 1);
  next.onclick = () => show(current + 1);
  close.onclick = () => viewer.close();
  viewer.addEventListener('keydown', event => {
    if (photos.length < 2) return;
    if (event.key === 'ArrowLeft') show(current - 1);
    if (event.key === 'ArrowRight') show(current + 1);
  });
  viewer.addEventListener('click', event => {
    if (event.target === viewer) viewer.close();
  });
})();
