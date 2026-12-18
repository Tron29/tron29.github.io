// Keep each event's photos together. The links also work without JavaScript.
(() => {
  const viewer = document.createElement('dialog');
  viewer.id = 'photo-viewer';
  viewer.innerHTML = `
    <img alt="">
    <div>
      <button type="button" aria-label="Previous photo">←</button>
      <span aria-live="polite"></span>
      <button type="button" aria-label="Next photo">→</button>
      <button type="button" autofocus>Close</button>
    </div>`;
  document.body.append(viewer);
  const [previous, next, close] = viewer.querySelectorAll('button');
  const image = viewer.querySelector('img');
  const counter = viewer.querySelector('span');
  let photos = [];
  let current = 0;

  function show(index) {
    current = (index + photos.length) % photos.length;
    const photo = photos[current];
    image.src = photo.href;
    image.alt = photo.querySelector('img').alt;
    counter.textContent = photos.length > 1 ? `${current + 1} of ${photos.length}` : '';
  }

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
    if (event.key === 'ArrowLeft') show(current - 1);
    if (event.key === 'ArrowRight') show(current + 1);
  });
  viewer.addEventListener('click', event => {
    if (event.target === viewer) viewer.close();
  });
})();
