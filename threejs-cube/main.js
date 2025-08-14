import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';

let currentCarModelFile = '';
let currentPaintHex = '#ff0000';
let selectedRimModelFile = '';
let selectedSpoilerModelFile = '';

// Scene setup
const scene = new THREE.Scene();
scene.background = new THREE.Color(0x00142d);

const camera = new THREE.PerspectiveCamera(75, window.innerWidth / window.innerHeight, 0.1, 5000);
camera.position.z = 6;
camera.position.y = 3;

const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setSize(window.innerWidth, window.innerHeight);
document.body.appendChild(renderer.domElement);
renderer.shadowMap.enabled = true;
renderer.outputEncoding = THREE.sRGBEncoding;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
document.addEventListener('DOMContentLoaded', () => {
  const paintBtn = document.getElementById('btn-paint');
  const rimsBtn = document.getElementById('btn-rims');
  const spoilersBtn = document.getElementById('btn-spoilers');

  const paintOptions = document.getElementById('paintOptions');
  const rimsOptions = document.getElementById('rimsOptions');
  const spoilersOptions = document.getElementById('spoilersOptions');

  function hideAllOptions() {
    paintOptions.style.display = 'none';
    rimsOptions.style.display = 'none';
    spoilersOptions.style.display = 'none';
  }

  paintBtn.addEventListener('click', () => {
    const isVisible = paintOptions.style.display === 'flex';
    hideAllOptions();
    paintOptions.style.display = isVisible ? 'none' : 'flex';
  });

  rimsBtn.addEventListener('click', () => {
    const isVisible = rimsOptions.style.display === 'flex';
    hideAllOptions();
    rimsOptions.style.display = isVisible ? 'none' : 'flex';
  });

  spoilersBtn.addEventListener('click', () => {
    const isVisible = spoilersOptions.style.display === 'flex';
    hideAllOptions();
    spoilersOptions.style.display = isVisible ? 'none' : 'flex';
  });

  // Paint color selection (reuse your existing logic)
  paintOptions.querySelectorAll('.color-btn').forEach(btn => {
    btn.addEventListener('click', () => {
      const color = btn.getAttribute('data-color');
      applyColorToCarBody(color);

      paintOptions.querySelectorAll('.color-btn').forEach(b => b.classList.remove('selected'));
      btn.classList.add('selected');
    });
  });

  // Rim selection
  rimsOptions.querySelectorAll('.option-btn').forEach(btn => {
    btn.addEventListener('click', () => {
      const rimFile = btn.getAttribute('data-rim');
      addRims(rimFile);
    });
  });

  // Spoiler selection
  spoilersOptions.querySelectorAll('.option-btn').forEach(btn => {
    btn.addEventListener('click', () => {
      const spoilerFile = btn.getAttribute('data-spoiler');
      addSpoiler(spoilerFile);
    });
  });
});

let model = null;
let rimsGroup = null;
let currentModelPath = '';

// Variables for rotation by drag
let isDragging = false;
let previousMousePosition = { x: 0, y: 0 };
let rotationX = 0; // Vertical rotation (limited)
let rotationY = 0; // Horizontal rotation

// Load car model
function loadCarModel(modelFilePath) {
  const loader = new GLTFLoader();
  const path = `./models/${modelFilePath}`;
  currentModelPath = modelFilePath;

  loader.load(
    path,
    (gltf) => {
      if (model) scene.remove(model);
      model = gltf.scene;

      model.traverse((child) => {
        if (child.isMesh && child.material) {
          const materials = Array.isArray(child.material) ? child.material : [child.material];
          materials.forEach((mat) => {
            if (mat.map) {
              mat.map.encoding = THREE.sRGBEncoding;
              mat.needsUpdate = true;
            }
          });
        }
      });

      model.scale.set(3, 3, 3);
      model.position.set(0, -1, -6);
      scene.add(model);

      applyColorToCarBody('#ff0000'); // default red

      // Reset rotation when loading new model
      rotationX = 0;
      rotationY = 0;
      updateModelRotation();
    },
    undefined,
    (error) => console.error('Error loading model:', error)
  );
}

function updateModelRotation() {
  if (!model) return;
  // Limit vertical rotation to avoid flipping
  const maxRotationX = Math.PI / 6; // ~30 degrees up/down
  rotationX = Math.min(maxRotationX, Math.max(-maxRotationX, rotationX));

  model.rotation.x = rotationX;
  model.rotation.y = rotationY;
}
window.showPaintOptions = function () {
  const colorBar = document.getElementById('paintOptions');
  if (colorBar.style.display === 'flex') {
    colorBar.style.display = 'none';
  } else {
    colorBar.style.display = 'flex';
  }
};

// Apply paint color to car body
function applyColorToCarBody(color) {
  if (!model) return;

  currentPaintHex = color;
  let painted = false;

  model.traverse((child) => {
    if (child.isMesh && child.material) {
      const materials = Array.isArray(child.material) ? child.material : [child.material];

      materials.forEach((mat) => {
        console.log('Trying material:', mat.name);
        if (mat.name.includes('CarBody_mat') || mat.name.toLowerCase().includes('body')) {
          if (mat.map) mat.map = null;
          mat.color.set(color);
          mat.needsUpdate = true;
          painted = true;
        }
      });
    }
  });

  if (!painted) {
    showMessage('No car body material found. Check material names.');
  }
}
document.addEventListener('DOMContentLoaded', () => {
  const colorButtons = document.querySelectorAll('.color-btn');

  colorButtons.forEach((btn) => {
    btn.addEventListener('click', () => {
      const color = btn.getAttribute('data-color');
      applyColorToCarBody(color);

      // Optional: highlight selected button
      document.querySelectorAll('.color-btn').forEach(b => b.classList.remove('selected'));
      btn.classList.add('selected');
    });
  });
});

// Remove default rims from car
function removeDefaultRims() {
  if (!model) return;
  const toRemove = [];
  model.traverse((child) => {
    if (child.isMesh && child.material) {
      const materials = Array.isArray(child.material) ? child.material : [child.material];
      for (const mat of materials) {
        if (mat.name === 'defaultRims_mat') {
          toRemove.push(child);
          break;
        }
      }
    }
  });
  toRemove.forEach((mesh) => {
    if (mesh.parent) mesh.parent.remove(mesh);
  });
}

function addRims(rimFileName, carModelPath = currentModelPath) {
  if (!model || !carModelPath) {
    showMessage('Please load a car model before applying rims.');
    return;
  }

  selectedRimModelFile = rimFileName;

  if (rimsGroup) {
    model.remove(rimsGroup);
    rimsGroup = null;
  }

  removeDefaultRims();

  const loader = new GLTFLoader();
  loader.load(
    `./models/${rimFileName}`,
    (gltf) => {
      const singleRim = gltf.scene;
      rimsGroup = new THREE.Group();

      // Scale set per car model later
      let rimPositions = [];

      const lowerPath = carModelPath.toLowerCase();

      if (lowerPath.includes('elantra')) {
        rimPositions = [
          new THREE.Vector3(0.7, 0, 1.38),
          new THREE.Vector3(-0.7, -0.009, 1.3),
          new THREE.Vector3(0.7, 0, -1.35),
          new THREE.Vector3(-0.7, -0.009, -1.38)
        ];
        singleRim.scale.set(0.021, 0.021, 0.021);
      } else if (lowerPath.includes('aston_martin')) {
        rimPositions = [
          new THREE.Vector3(0.65, 0.02, 1.1),
          new THREE.Vector3(-0.65, 0.02, 1.1),
          new THREE.Vector3(0.65, 0.02, -1.15),
          new THREE.Vector3(-0.65, 0.02, -1.15)
        ];
        singleRim.scale.set(0.02, 0.02, 0.02);
      } else if (lowerPath.includes('ioniq')) {
        rimPositions = [
          new THREE.Vector3(0.65, 0.02, 1.31),
          new THREE.Vector3(-0.65, 0.02, 1.31),
          new THREE.Vector3(0.65, 0.02, -0.97),
          new THREE.Vector3(-0.65, 0.02, -0.97)
        ];
        singleRim.scale.set(0.02, 0.02, 0.02);
      } else if (lowerPath.includes('bmw_m4')) {
        rimPositions = [
          new THREE.Vector3(0.5, -0.1, 1.31),
          new THREE.Vector3(-0.65, -0.1, 1.31),
          new THREE.Vector3(0.5, -0.1, -0.75),
          new THREE.Vector3(-0.65, -0.1, -0.75)
        ];
        singleRim.scale.set(0.018, 0.018, 0.018);
      }

      rimPositions.forEach((pos, index) => {
        const rimClone = singleRim.clone();
        rimClone.position.copy(pos);
        if (index === 1 || index === 3) rimClone.rotation.y = Math.PI;
        rimsGroup.add(rimClone);
      });

      model.add(rimsGroup);
    },
    undefined,
    (error) => console.error('Error loading rim model:', error)
  );
}

function removeDefaultSpoiler() {
  if (!model) return;

  const toRemove = [];
  model.traverse((child) => {
    if (child.isMesh && child.material) {
      const materials = Array.isArray(child.material) ? child.material : [child.material];
      for (const mat of materials) {
        if (mat.name === 'defaultSpoiler_mat') {
          toRemove.push(child);
          break;
        }
      }
    }
  });

  toRemove.forEach((mesh) => {
    if (mesh.parent) mesh.parent.remove(mesh);
  });
}

// Add spoiler
function addSpoiler(spoilerFilePath) {
  if (!model) return;
  selectedSpoilerModelFile = spoilerFilePath;

  if (!currentModelPath) {
    showMessage('Please load a car model before adding a spoiler.');
    return;
  }

  removeDefaultSpoiler();

  const oldSpoiler = model.getObjectByName('customSpoiler');
  if (oldSpoiler) model.remove(oldSpoiler);

  const loader = new GLTFLoader();
  loader.load(
    `./models/${spoilerFilePath}`,
    (gltf) => {
      const spoiler = gltf.scene;
      spoiler.name = 'customSpoiler';
      

      let position = new THREE.Vector3(0, 1.15, -2.28);
      let scale = new THREE.Vector3(0.8, 0.8, 0.8);

      const lower = currentModelPath.toLowerCase();
      if (lower.includes('elantra')) {
        position.set(0, 1.1, -2.25);
        scale.set(0.9, 0.9, 0.9);
      } else if (lower.includes('aston_martin')) {
        position.set(-0.005, 0.9, -1.8);
        scale.set(0.85, 0.85, 0.85);
      } else if (lower.includes('ioniq')) {
        position.set(0, 1, -1.55);
        scale.set(0.8, 0.8, 0.8);
      } else if (lower.includes('bmw_m4')) {
        position.set(-0.08, 0.8, -1.5);
        scale.set(0.6, 0.6, 0.6);
      }

      spoiler.position.copy(position);
      spoiler.scale.copy(scale);

      model.add(spoiler);
      console.log('Spoiler loaded at', spoiler.position);
    },
    undefined,
    (error) => console.error('Error loading spoiler:', error)
  );
}



// Show temporary message
function showMessage(text) {
  let messageDiv = document.getElementById('message');
  if (!messageDiv) {
    messageDiv = document.createElement('div');
    messageDiv.id = 'message';
    messageDiv.style.position = 'fixed';
    messageDiv.style.bottom = '50px';
    messageDiv.style.left = '50%';
    messageDiv.style.transform = 'translateX(-50%)';
    messageDiv.style.padding = '10px 20px';
    messageDiv.style.backgroundColor = 'rgba(0,0,0,0.7)';
    messageDiv.style.color = '#fff';
    messageDiv.style.fontFamily = 'Arial, sans-serif';
    messageDiv.style.borderRadius = '5px';
    messageDiv.style.zIndex = '1000';
    document.body.appendChild(messageDiv);
  }
  messageDiv.textContent = text;
  messageDiv.style.display = 'block';
  setTimeout(() => {
    messageDiv.style.display = 'none';
  }, 2500);
}



// Event handlers for rotation
function onMouseDown(event) {
  isDragging = true;
  previousMousePosition.x = event.clientX;
  previousMousePosition.y = event.clientY;
}

function onMouseMove(event) {
  if (!isDragging) return;

  
  const deltaY = event.clientY - previousMousePosition.y;

  // Rotate model based on mouse movement
    // sensitivity
  rotationX += deltaY * 0.005;
  const minY = -Math.PI / 1.5;
  const maxY = Math.PI / 1.5;

rotationY = Math.min(Math.max(rotationY, minY), maxY);

  updateModelRotation();

  previousMousePosition.x = event.clientX;
  previousMousePosition.y = event.clientY;
}

function onMouseUp(event) {
  isDragging = false;
}

function onTouchStart(event) {
  if (event.touches.length === 1) {
    isDragging = true;
    previousMousePosition.x = event.touches[0].clientX;
    previousMousePosition.y = event.touches[0].clientY;
  }
}

function onTouchMove(event) {
  if (!isDragging || event.touches.length !== 1) return;

  const deltaX = event.touches[0].clientX - previousMousePosition.x;
  const deltaY = event.touches[0].clientY - previousMousePosition.y;

  rotationY += deltaX * 0.005;
  

  updateModelRotation();

  previousMousePosition.x = event.touches[0].clientX;
  previousMousePosition.y = event.touches[0].clientY;
}

function onTouchEnd(event) {
  isDragging = false;
}

// Add event listeners
renderer.domElement.addEventListener('mousedown', onMouseDown, false);
renderer.domElement.addEventListener('mousemove', onMouseMove, false);
renderer.domElement.addEventListener('mouseup', onMouseUp, false);
renderer.domElement.addEventListener('mouseleave', onMouseUp, false);

renderer.domElement.addEventListener('touchstart', onTouchStart, false);
renderer.domElement.addEventListener('touchmove', onTouchMove, false);
renderer.domElement.addEventListener('touchend', onTouchEnd, false);
renderer.domElement.addEventListener('touchcancel', onTouchEnd, false);

// Handle window resize
window.addEventListener('resize', () => {
  camera.aspect = window.innerWidth / window.innerHeight;
  camera.updateProjectionMatrix();

  renderer.setSize(window.innerWidth, window.innerHeight);
});

// Animation loop
function animate() {
  requestAnimationFrame(animate);
  renderer.render(scene, camera);
}
animate();


function saveCustomization() {
  const customization = {
    carModel: currentModelPath,
    paintColor: currentPaintHex,
    rimFilePath: selectedRimModelFile,
    spoilerFilePath: selectedSpoilerModelFile,
    timestamp: new Date().toISOString()
  };

  alert("Customization saved successfully!");

  if (window.flutter_inappwebview && typeof window.flutter_inappwebview.callHandler === 'function') {
    window.flutter_inappwebview.callHandler('saveCustomization', customization)
      .then(response => {
        console.log('Customization saved via native handler:', response);
      })
      .catch(err => {
        console.error('Error saving customization:', err);
        alert('Error saving customization in app: ' + err);
      });
  } else {
    console.error('flutter_inappwebview not available');
    alert('Error: Cannot save customization outside app environment.');
  }
}


// You can call this function when the Save button is clicked
document.addEventListener("DOMContentLoaded", function () {
  const saveButton = document.getElementById("saveButton");
  if (!saveButton) {
    console.error("Save button not found in the DOM.");
    return;
  }

  saveButton.onclick = () => {
    saveCustomization();
  };
});


// Example usage:
// loadCarModel('bmw_m4.glb');
// addRims('rim_model.glb');
// addSpoiler('spoiler_model.glb');
window.loadCarModel = loadCarModel;
window.applyColorToCarBody = applyColorToCarBody;
window.addRims = addRims;
window.addSpoiler = addSpoiler;





