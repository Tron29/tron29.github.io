const projects={
uav:{category:'AIRCRAFT DESIGN · TEAM CAPSTONE',title:'Three-motor tilt-rotor UAV',lead:'Led the complete design and manufacturing of a team-built aircraft, from aerodynamic analysis to an integrated flying prototype.',image:'uav-workshop-integration.webp',alt:'Complete UAV prototype during workshop integration',role:'Led the complete aircraft design and manufacturing within a four-person capstone team. Also performed aerodynamic and CFD analysis and developed MATLAB code for tilt-servo torque calculations.',method:'Used XFLR5 and ANSYS Fluent to assess aerodynamic behavior. The servo calculation considered gravity, inertia, gyroscopic effects, thrust offset and friction.',result:'The 3.4 kg prototype demonstrated stable VTOL, hover-to-cruise transitions and autonomous waypoint flights. Calculated tilt-servo torque was 0.386 N·m.',note:'Flight achievements are team outcomes; my role combined overall design and manufacturing leadership with aerodynamic analysis and tilt-servo calculations.'},
fuselage:{category:'PARAMETRIC DESIGN · MANUFACTURING',title:'A modular, repairable fuselage',lead:'Replacing glued assemblies with removable sections made repairs and design changes easier to manage.',image:'joint.png',alt:'CAD detail of a screw-and-insert assembly joint',role:'Led the fuselage redesign and developed a sketch-driven CAD extension to regenerate bosses, holes and insert seats.',method:'Replaced glued sections with screw-and-insert connections. A single driving sketch controls assembly features, while damaged sections can be reprinted individually.',result:'Localized repair/reprint time decreased from 28 hours to 40 minutes by replacing individual sections instead of the entire fuselage. Sketch-driven assembly features reduced repeated modeling work.',note:'The timing measures localized repair/reprint work; it excludes manufacturing the complete airframe.'},
structure:{category:'STRUCTURAL ANALYSIS · ANSYS MECHANICAL',title:'Bolt preload, contact and failure',lead:'Contact simulations examined how preload changes bracket stress and interface behavior.',image:'bracket-mesh.png',alt:'Finite element mesh of the bolted bracket assembly',role:'Built a contact FEA model and compared stress predictions with hand calculations.',method:'Applied 5 kN pin loading with 0 and 0.05 mm bolt preadjustment. A separate high-load case used 100 kN external pin loading with calculated bolt pretension.',result:'The 5 kN case with 0.05 mm preadjustment predicted 294 MPa peak bracket stress. In the 100 kN case, contact stayed closed, but component stresses exceeded yield limits.',note:'Simulation results identify stresses above the material yield limits; nonlinear plastic deformation was not validated.'},
vibration:{category:'VIBRATION · TEAM PROJECT WITH BARAN CEBECI',title:'Rear-view mirror vibration control',lead:'Reducing the mirror response to low-frequency cabin sound through mount design and damping.',image:'mirror-response.png',alt:'Concept 3 Z-direction harmonic displacement response graph',role:'Performed modal and harmonic FEA to compare three mirror mounting concepts.',method:'Compared the original mount with redesigned stiffness and damping concepts, focusing on the 20–200 Hz acoustic band. The harmonic model applied uniform pressure loading.',result:'Concept 3, with the redesigned mount and added damping, produced the lowest reported displacement peak among the three designs.',note:'This comparison is based on modal and harmonic simulations; physical vibration testing was not performed.'},
thermal:{category:'THERMAL DESIGN · GROUP 34',title:'MATLAB heat-exchanger optimization',lead:'A bounded design search to minimize shell-and-tube exchanger mass while approaching the required cooling duty.',role:'Co-developed MATLAB optimization linking geometry, flow regime, fouling, thermal performance and mass.',method:'Three 21-point geometry sweeps give 9,261 combinations of tube diameter, shell diameter and tube length. A further tube-count loop evaluates candidates using heat-transfer correlations, wall and fouling resistances, and LMTD. The code retains the lightest candidate meeting its 1% duty tolerance.',result:'The selected design has a mass of 3.75 tonnes and a predicted duty of 6.541 MW against a 6.584 MW target: 0.64% below target and within the 1% tolerance. Tube length is 6.93 m, with a predicted hot outlet temperature of 23.17°C.',note:'The result is the lightest accepted design in the sampled search; global optimality was not established. Pressure drop and pumping power were not modeled.'},
robotics:{category:'ROBOTICS & CONTROLS · MATLAB / SIMULINK',title:'Trajectory control for a haptic arm',lead:'Closed-loop control for a PHANToM Premium 1.5 arm following a two-segment 3D path.',image:'robot-error.png',alt:'Original simulated tracking-error plot',role:'Built the dynamics model, kinematics and Cartesian PID controller.',method:'Modeled the closed-loop system in MATLAB and Simulink, with three-axis feedback and force saturation of ±1 N per axis.',result:'Simulated peak tracking error was 4.2 mm, falling below 0.5 mm by 4 seconds. The path completed in 10 seconds.',note:'Simulation results use a force limit of ±1 N independently on each axis.'}
};
const projectGalleries={"uav": [{"src": "vtol-test.webp", "alt": "Team members with the tilt-rotor prototype and a multirotor on the floodlit field", "caption": "Vertical takeoff test session at Koç University"}, {"src": "kuava-projects.webp", "alt": "Team members and faculty with the three-motor aircraft and project posters", "caption": "Presenting our tilt-rotor project at Koç University"}, {"src": "uav-completed-aircraft.webp", "alt": "Completed three-motor aircraft before testing", "caption": "Completed three-motor aircraft before testing"}, {"src": "uav-exploded-assembly.webp", "alt": "Exploded CAD assembly of the airframe", "caption": "Exploded CAD assembly of the airframe"}, {"src": "uav-tail-servo.webp", "alt": "Tail structure and servo integration · CAD", "caption": "Tail structure and servo integration · CAD"}, {"src": "uav-tilt-mechanism.png", "alt": "Tilt mechanism and servo integration", "caption": "Tilt mechanism and servo integration"}, {"src": "uav-wing-manufacturing.png", "alt": "Printed wing sections during manufacturing", "caption": "Printed wing sections during manufacturing"}, {"src": "uav-wing-reinforcement.png", "alt": "Carbon-fiber reinforcement inside the wing", "caption": "Carbon-fiber reinforcement inside the wing"}, {"src": "uav-flight-pitch.png", "alt": "Measured pitch response from the team’s flight report", "caption": "Measured pitch response from the team’s flight report"}], "fuselage": [{"src": "fuselage-solid-model.png", "alt": "Modular fuselage assembly · CAD", "caption": "Modular fuselage assembly · CAD"}, {"src": "fuselage.png", "alt": "Section layout and internal geometry", "caption": "Section layout and internal geometry"}], "structure": [{"src": "bracket-assembly.png", "alt": "Bolted bracket assembly · CAD", "caption": "Bolted bracket assembly · CAD"}, {"src": "bracket-drawing.png", "alt": "Dimensioned bracket drawing", "caption": "Dimensioned bracket drawing"}, {"src": "bracket-stress.png", "alt": "Bracket stress distribution · simulation", "caption": "Bracket stress distribution · simulation"}], "vibration": [{"src": "mirror-original-mount.png", "alt": "Original mirror mounting design", "caption": "Original mirror mounting design"}, {"src": "mirror-redesigned-mount.png", "alt": "Third design without the clamping stem", "caption": "Third design without the clamping stem"}, {"src": "mirror-clamping-stem.png", "alt": "Third design with the clamping stem", "caption": "Third design with the clamping stem"}, {"src": "mirror-mode-shape.png", "alt": "Third design · first simulated mode shape", "caption": "Third design · first simulated mode shape"}], "robotics": [{"src": "robot-control.png", "alt": "Closed-loop control architecture · Simulink", "caption": "Closed-loop control architecture · Simulink"}, {"src": "robot-trajectory.png", "alt": "Simulated end-effector trajectory in 3D", "caption": "Simulated end-effector trajectory in 3D"}]};
projectGalleries.uav.push({src:"uav-prototype.png",alt:"Aircraft on the workshop table",caption:"Prototype integration in the workshop"});
function projectGallery(key){const images=projectGalleries[key];return images?`<section class="project-gallery"><h3>Design & development gallery</h3><p class="gallery-hint">Open any image to see the full detail.</p><div class="project-gallery-grid">${images.map(img=>`<figure><a href="assets/${img.src}" target="_blank" rel="noopener" aria-label="Open full image: ${img.alt}"><img src="assets/${img.src}" alt="${img.alt}" loading="lazy"></a><figcaption>${img.caption}</figcaption></figure>`).join('')}</div></section>`:'';}
function projectFilm(key){return key==='uav'?`<section class="project-film" aria-labelledby="film-title"><h3 id="film-title">From design to flight</h3><p class="gallery-hint">A 54-second team capstone film: analysis, workshop integration and flight testing.</p><video controls playsinline preload="none" poster="assets/uav-completed-aircraft.webp" aria-label="UAV capstone project film"><source src="assets/uav-capstone-film.mp4" type="video/mp4">Your browser cannot play this video. <a href="assets/uav-capstone-film.mp4">Download the film</a>.</video><p class="film-description">The film follows aerodynamic modeling, hands-on aircraft assembly and CAD development, then shows the prototype flying during outdoor tests. It closes with the team’s original exhibition invitation.</p><a class="text-link" href="assets/uav-capstone-film.mp4" download>Download the capstone film ↓</a></section>`:'';}
function resourceLinks(r){
 const read=r.format==='PDF'?`<a href="${r.url}" target="_blank" rel="noopener" aria-label="${r.readLabel||'Read PDF'}: ${r.title}">${r.readLabel||'Read PDF'} ↗</a>`:'';
 const download=`<a href="${r.url}" download aria-label="Download ${r.title} (${r.format})">Download ${r.format} ↓</a>`;
 const editable=r.editable?`<a href="${r.editable.url}" download aria-label="${r.editable.label}: ${r.title}">${r.editable.label} ↓</a>`:'';
 return read+download+editable;
}
function projectDownloads(key){const files=portfolioResources.filter(r=>r.projects.includes(key));return files.length?`<section class="project-resources"><h3>Project files</h3>${files.map(r=>`<div><span>${r.title}<small>${r.type}</small></span><nav aria-label="${r.title} files">${resourceLinks(r)}</nav></div>`).join('')}</section>`:'';}
const library=document.getElementById('resource-list');
if(library)library.innerHTML=portfolioResources.map(r=>`<article class="resource-row"><div><p class="resource-type">${r.type} · ${r.formats||r.format} · ${r.bytes>=1048576?(r.bytes/1048576).toFixed(1)+' MB':Math.ceil(r.bytes/1024)+' KB'}</p><h3>${r.title}</h3><p>${r.description}</p></div><nav class="resource-actions" aria-label="${r.title} files">${resourceLinks(r)}</nav></article>`).join('');
const dialog=document.getElementById('project-dialog');let opener;
document.querySelectorAll('[data-project]').forEach(button=>button.addEventListener('click',()=>{const p=projects[button.dataset.project];document.querySelector('.dialog-top > span').textContent='Project details';opener=button;document.getElementById('dialog-content').innerHTML=`<article class="dialog-body"><p class="eyebrow">${p.category}</p><h2 id="dialog-title">${p.title}</h2><p class="dialog-lead">${p.lead}</p>${p.image?`<figure class="dialog-image"><img src="assets/${p.image}" alt="${p.alt}"></figure>`:''}<div class="detail-columns"><section><h3>My contribution</h3><p>${p.role}</p></section><section><h3>Engineering approach</h3><p>${p.method}</p></section></div><section class="detail-result"><h3>Results & findings</h3><p>${p.result}</p><p class="detail-note">${p.note}</p></section>${projectFilm(button.dataset.project)}${projectGallery(button.dataset.project)}${projectDownloads(button.dataset.project)}<a class="text-link" href="downloads/Islam_Muradov_Portfolio.pdf" target="_blank" rel="noopener">View the portfolio PDF ↗</a></article>`;dialog.showModal();dialog.scrollTop=0;document.body.classList.add('body-modal');}));
document.getElementById('close-dialog').addEventListener('click',()=>dialog.close());dialog.addEventListener('click',e=>{if(e.target===dialog){const r=dialog.getBoundingClientRect();if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)dialog.close();}});dialog.addEventListener('close',()=>{dialog.querySelectorAll('video').forEach(video=>video.pause());document.body.classList.remove('body-modal');opener?.focus();});

document.querySelectorAll('[data-experience]').forEach(button=>button.addEventListener('click',()=>{
 opener=button;
 document.querySelector('.dialog-top > span').textContent='Experience';
 document.getElementById('dialog-content').replaceChildren(document.getElementById('refinery-details').content.cloneNode(true));
 dialog.showModal();dialog.scrollTop=0;document.body.classList.add('body-modal');
}));

document.querySelectorAll('[data-education]').forEach(button=>button.addEventListener('click',()=>{
 opener=button;
 document.querySelector('.dialog-top > span').textContent='Coursework';
 document.getElementById('dialog-content').replaceChildren(document.getElementById(button.dataset.education+'-coursework').content.cloneNode(true));
 dialog.showModal();dialog.scrollTop=0;document.body.classList.add('body-modal');
}));

const menu = document.querySelector('#menu');
const navigation = document.querySelector('#navigation');
function toggleMenu(open) {
  navigation.classList.toggle('expanded', open);
  menu.setAttribute('aria-expanded', String(open));
}
menu.addEventListener('click', () => toggleMenu(!navigation.classList.contains('expanded')));
document.addEventListener('click', event => {
  if (!menu.contains(event.target)) toggleMenu(false);
});
document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && navigation.classList.contains('expanded')) {
    toggleMenu(false);
    menu.focus();
  }
});

function selectButton(group, action) {
  const buttons = document.querySelectorAll(group + ' button');
  buttons.forEach(button => button.addEventListener('click', () => {
    buttons.forEach(item => item.setAttribute('aria-pressed', String(item === button)));
    action(button);
  }));
}
selectButton('.switch', button => {
  document.querySelectorAll('.visual > div').forEach(view => {
    view.hidden = view.id !== button.getAttribute('aria-controls');
  });
});
selectButton('.filters', button => {
  const group = button.textContent;
  document.querySelectorAll('.project').forEach(item => {
    item.hidden = group !== 'All' && item.dataset.group !== group;
  });
});

const movie = document.querySelector('#movie');
const player = movie.querySelector('video');
document.querySelector('#play').addEventListener('click', () => {
  movie.showModal();
  document.body.classList.add('body-modal');
  player.play().catch(() => { /* Native playback controls remain available. */ });
});
movie.querySelector('button').addEventListener('click', () => movie.close());
movie.addEventListener('click', event => {
  if (event.target === movie) movie.close();
});
movie.addEventListener('close', () => {
  player.pause();
  document.body.classList.remove('body-modal');
});
