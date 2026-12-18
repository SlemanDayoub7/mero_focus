/* Static page behaviour: copy, links, navigation and scroll motion. */
(function () {
  'use strict';

  var strings = window.LANDING_I18N || {};
  var releases = window.LANDING_RELEASE_URL;
  var root = document.documentElement;
  var lang = (root.getAttribute('lang') || 'ar').slice(0, 2);
  var dict = strings[lang] || strings.ar || {};
  var reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  function lookup(path) {
    return path.split('.').reduce(function (value, part) {
      return value == null ? undefined : value[part];
    }, dict);
  }

  function applyCopy() {
    document.querySelectorAll('[data-i18n]').forEach(function (node) {
      var value = lookup(node.getAttribute('data-i18n'));
      if (value != null) node.textContent = value;
    });
    document.querySelectorAll('[data-i18n-html]').forEach(function (node) {
      var value = lookup(node.getAttribute('data-i18n-html'));
      if (value != null) node.innerHTML = value;
    });
    document.querySelectorAll('[data-i18n-index]').forEach(function (node) {
      var value = lookup(node.getAttribute('data-i18n-index'));
      if (value != null) node.textContent = value;
    });
  }

  function applyLinks() {
    if (!releases) return;
    document.querySelectorAll('[data-cta]').forEach(function (node) {
      node.setAttribute('href', releases);
      if (!node.hasAttribute('target')) node.setAttribute('rel', 'noopener');
    });
    var year = document.getElementById('year');
    if (year) year.textContent = String(new Date().getFullYear());
  }

  function wrapTagline() {
    var tagline = document.querySelector('[data-tagline] .tagline-text');
    if (!tagline) return;
    var words = tagline.textContent.trim().split(/\s+/);
    tagline.textContent = '';
    words.forEach(function (word) {
      var span = document.createElement('span');
      span.className = 'word';
      span.textContent = word;
      tagline.appendChild(span);
      tagline.appendChild(document.createTextNode(' '));
    });
    return Array.prototype.slice.call(tagline.querySelectorAll('.word'));
  }

  function observe(selector, className, options) {
    var nodes = Array.prototype.slice.call(document.querySelectorAll(selector));
    if (!nodes.length) return;
    if (reduced || !('IntersectionObserver' in window)) {
      nodes.forEach(function (node) { node.classList.add(className); });
      return;
    }
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        entry.target.classList.add(className);
        observer.unobserve(entry.target);
      });
    }, options || { threshold: 0.15 });
    nodes.forEach(function (node) { observer.observe(node); });
    return observer;
  }

  function observeWords(words) {
    if (!words || !words.length) return;
    if (reduced || !('IntersectionObserver' in window)) {
      words.forEach(function (word) { word.classList.add('is-lit'); });
      return;
    }
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        entry.target.classList.add('is-lit');
        observer.unobserve(entry.target);
      });
    }, { threshold: 1, rootMargin: '0px 0px -12% 0px' });
    words.forEach(function (word) { observer.observe(word); });
  }

  function setupNav() {
    var toggle = document.querySelector('.nav-toggle');
    var links = document.getElementById('nav-links');
    if (!toggle || !links) return;
    toggle.addEventListener('click', function () {
      var open = links.classList.toggle('is-open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    links.addEventListener('click', function (event) {
      if (event.target.closest('a')) {
        links.classList.remove('is-open');
        toggle.setAttribute('aria-expanded', 'false');
      }
    });
  }

  function setupLanguage() {
    document.querySelectorAll('.lang-switch a').forEach(function (link) {
      if (link.getAttribute('lang') === lang) link.classList.add('is-current');
    });
  }

  applyCopy();
  applyLinks();
  setupNav();
  setupLanguage();
  observe('.reveal', 'is-visible');
  observeWords(wrapTagline());
})();
