(() => {
    'use strict';

    const side = document.getElementById('side');
    const shade = document.getElementById('shade');
    const menu = document.querySelector('.gym-menu');
    const drawer = window.matchMedia('(max-width: 1080px)');

    function toggleMenu(open, restoreFocus = false) {
        side.classList.toggle('open', open);
        shade.hidden = !open;
        menu.setAttribute('aria-expanded', String(open));
        if (open) {
            (side.querySelector('[aria-current="page"]') || side.querySelector('nav a')).focus();
        } else if (restoreFocus) {
            menu.focus();
        }
    }

    menu.addEventListener('click', () => toggleMenu(true));
    shade.addEventListener('click', () => toggleMenu(false, true));
    document.addEventListener('keydown', event => {
        if (event.key === 'Escape' && side.classList.contains('open')) {
            toggleMenu(false, true);
        }
    });
    drawer.addEventListener('change', () => toggleMenu(false));
})();
