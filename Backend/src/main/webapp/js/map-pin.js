// Pin icon shared by the location picker and the campus maps: a teardrop colored by post type (red for LOST,
// green for FOUND, the app's blue for anything else, e.g. the location picker). The markup is a fixed string
// with no item text.
(function () {
  'use strict';

  window.sfPinIcon = function (kind) {
    var fill = kind === 'LOST' ? '#d93025' : kind === 'FOUND' ? '#1e8e3e' : '#0055a2';
    var dot = '#ffffff';
    return L.divIcon({
      className: 'sf-pin',
      html: '<svg width="34" height="44" viewBox="0 0 40 52" aria-hidden="true">'
        + '<path d="M20 50C20 50 36 33 36 19A16 16 0 0 0 4 19C4 33 20 50 20 50Z" fill="' + fill + '"/>'
        + '<circle cx="20" cy="19" r="6" fill="' + dot + '"/></svg>',
      iconSize: [34, 44],
      iconAnchor: [17, 44],
      popupAnchor: [0, -40]
    });
  };
})();
