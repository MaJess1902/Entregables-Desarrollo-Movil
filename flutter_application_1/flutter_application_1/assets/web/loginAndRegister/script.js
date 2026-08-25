const signUpButton = document.getElementById('signUp');
const signInButton = document.getElementById('signIn');

const mobileSignUpButton = document.getElementById('mobileSignUp');
const mobileSignInButton = document.getElementById('mobileSignIn');

const container = document.getElementById('container');

// Control del panel deslizante
function showSignUp() {
  container.classList.add('right-panel-active');
}

function showSignIn() {
  container.classList.remove('right-panel-active');
}

if (signUpButton) signUpButton.addEventListener('click', showSignUp);
if (signInButton) signInButton.addEventListener('click', showSignIn);
if (mobileSignUpButton) mobileSignUpButton.addEventListener('click', showSignUp);
if (mobileSignInButton) mobileSignInButton.addEventListener('click', showSignIn);

// ----------------------------------------------------
// FUNCIONES DE VALIDACIÓN
// ----------------------------------------------------

// Formato de correo válido (ejemplo@dominio.com)
function isValidEmail(email) {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email);
}

// Validación de contraseña segura
function isValidPassword(password) {
  // Mínimo 8 caracteres, al menos una mayúscula y al menos un carácter especial
  const minLength = password.length >= 8;
  const hasUpperCase = /[A-Z]/.test(password);
  const hasSpecialChar = /[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>\/?]/.test(password);

  return minLength && hasUpperCase && hasSpecialChar;
}

// ----------------------------------------------------
// COMUNICACIÓN CON FLUTTER
// ----------------------------------------------------

// Acción de Iniciar Sesión
document.getElementById('btnSignIn').addEventListener('click', function() {
  const email = document.getElementById('loginEmail').value.trim();
  const password = document.getElementById('loginPassword').value.trim();

  if (!email || !password) {
    showAlert('Por favor completa todos los campos.');
    return;
  }

  if (!isValidEmail(email)) {
    showAlert('Ingresa un correo electrónico válido.');
    return;
  }

  if (window.AuthChannel) {
    window.AuthChannel.postMessage(JSON.stringify({
      action: 'login',
      email: email,
      password: password
    }));
  } else {
    console.error('El canal AuthChannel no está disponible');
  }
});

// Acción de Registro
document.getElementById('btnSignUp').addEventListener('click', function() {
  const name = document.getElementById('regName').value.trim();
  const email = document.getElementById('regEmail').value.trim();
  const password = document.getElementById('regPassword').value.trim();

  // 1. Campos obligatorios
  if (!name || !email || !password) {
    showAlert('Por favor completa todos los campos.');
    return;
  }

  // 2. Formato de correo
  if (!isValidEmail(email)) {
    showAlert('Ingresa un correo válido (ejemplo: usuario@correo.com).');
    return;
  }

  // 3. Reglas avanzadas de contraseña
  if (!isValidPassword(password)) {
    showAlert('La contraseña debe tener al menos 8 caracteres, una letra mayúscula y un carácter especial.');
    return;
  }

  if (window.AuthChannel) {
    window.AuthChannel.postMessage(JSON.stringify({
      action: 'register',
      name: name,
      email: email,
      password: password
    }));
  } else {
    console.error('El canal AuthChannel no está disponible');
  }
});

// Captura de errores desde Flutter
function showError(message) {
  showAlert(message);
}

// ----------------------------------------------------
// MODAL PERSONALIZADO
// ----------------------------------------------------
function showAlert(message) {
  document.getElementById('alert-message').innerText = message;
  document.getElementById('custom-alert').classList.remove('hidden');
}

function closeAlert() {
  document.getElementById('custom-alert').classList.add('hidden');
}
// Accion de Olvidaste tu contraseña
const forgotPass = document.getElementById('forgotPass');
if (forgotPass) {
  forgotPass.addEventListener('click', function(e) {
    e.preventDefault(); // Evita que la recargue la página

    const email = document.getElementById('loginEmail').value.trim();

    if (!email) {
      showAlert('Por favor ingresa tu correo electrónico en el campo para restablecer tu contraseña.');
      return;
    }

    if (!isValidEmail(email)) {
      showAlert('Ingresa un correo electrónico válido.');
      return;
    }

    if (window.AuthChannel) {
      window.AuthChannel.postMessage(JSON.stringify({
        action: 'resetPassword',
        email: email
      }));
    } else {
      console.error('El canal AuthChannel no está disponible');
    }
  });
}