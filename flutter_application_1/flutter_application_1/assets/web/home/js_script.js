document.addEventListener('DOMContentLoaded', function() {
  const hamburger = document.getElementById('hamburger');
  const mobileNav = document.getElementById('mobile-nav');
  const header = document.getElementById('header');
  const links = document.querySelectorAll('.mobile-nav a, .main-nav a');
  const btnLogout = document.getElementById('btnLogout');

  function toggleMenu(open) {
    const isOpen = open !== undefined ? open : !mobileNav.classList.contains('is-open');
    
    mobileNav.classList.toggle('is-open', isOpen);
    hamburger.classList.toggle('is-active', isOpen);
    
    mobileNav.setAttribute('aria-hidden', !isOpen);
    hamburger.setAttribute('aria-expanded', isOpen);
    
    document.body.style.overflow = isOpen ? 'hidden' : '';
  }

  // Evento botón hamburguesa
  if (hamburger && mobileNav) {
    hamburger.addEventListener('click', function() {
      toggleMenu();
    });
  }

  // Cerrar al dar click en un enlace
  links.forEach(link => {
    link.addEventListener('click', function() {
      if (mobileNav && mobileNav.classList.contains('is-open')) {
        toggleMenu(false);
      }
    });
  });

  // Header background en scroll
  const onScroll = () => {
    if (window.scrollY > 40) {
      header.classList.add('scrolled');
    } else {
      header.classList.remove('scrolled');
    }
  };
  window.addEventListener('scroll', onScroll);
  onScroll();

  // Año dinámico en el footer
  const yearEl = document.getElementById('year');
  if (yearEl) yearEl.textContent = new Date().getFullYear();

  // ----------------------------------------------------
  // EVENTO DE CERRAR SESIÓN (COMUNICACIÓN CON FLUTTER)
  // ----------------------------------------------------
  if (btnLogout) {
    btnLogout.addEventListener('click', function(e) {
      e.preventDefault();
      
      if (window.AuthChannel) {
        window.AuthChannel.postMessage(JSON.stringify({
          action: 'logout'
        }));
      } else {
        console.error('El canal AuthChannel no está disponible');
      }
    });
  }
});