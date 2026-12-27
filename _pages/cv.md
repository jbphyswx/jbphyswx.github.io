---
layout: cv
title: "CV"
permalink: /cv/
author_profile: true
cv_pdf: /files/Benjamin,Jordan_CV.pdf
redirect_from:
  - /resume
---

<section class="cv-section">
  <h2 class="cv-section__heading">Education</h2>

  <div class="cv-entry">
    <div class="cv-entry__row">
      <span class="cv-entry__title">Ph.D.   Environmental Science &amp; Engineering</span>
      <span class="cv-entry__date">2026 (expected)</span>
    </div>
    <div class="cv-entry__org">California Institute of Technology</div>
    <div class="cv-entry__detail">Advisor: Professor Tapio Schneider</div>
  </div>

  <div class="cv-entry">
    <div class="cv-entry__row">
      <span class="cv-entry__title">M.S.   Environmental Science &amp; Engineering</span>
      <span class="cv-entry__date">2021</span>
    </div>
    <div class="cv-entry__org">California Institute of Technology</div>
  </div>

  <div class="cv-entry">
    <div class="cv-entry__row">
      <span class="cv-entry__title">B.S.   Physics; Earth, Atmospheric &amp; Planetary Sciences</span>
      <span class="cv-entry__date">2019</span>
    </div>
    <div class="cv-entry__org">Massachusetts Institute of Technology</div>
  </div>
</section>

<section class="cv-section">
  <h2 class="cv-section__heading">Work Experience</h2>

  <div class="cv-entry">
    <div class="cv-entry__row">
      <span class="cv-entry__title">Coming Soon</span>
      <span class="cv-entry__date">TBD</span>
    </div>
    <div class="cv-entry__org">Dolorem Ipsum</div>
    <div class="cv-entry__detail">Supervisor: Professor Git</div>
  </div>
</section>

<section class="cv-section">
  <h2 class="cv-section__heading">Skills</h2>
  <ul class="cv-tags">
    <li>TBD 1</li>
    <li>TBD 2</li>
    <li>TBD 2.1</li>
  </ul>
</section>

{% if site.publications.size > 0 %}
<section class="cv-section">
  <h2 class="cv-section__heading">Publications</h2>
  {% include cv-publications.html %}
</section>
{% endif %}

<section class="cv-section">
  <h2 class="cv-section__heading">Talks</h2>
  {% include cv-talks.html %}
</section>

{% if site.teaching.size > 0 %}
<section class="cv-section">
  <h2 class="cv-section__heading">Teaching</h2>
  {% include cv-teaching.html %}
</section>
{% endif %}

<section class="cv-section">
  <h2 class="cv-section__heading">Service &amp; Leadership</h2>
  <ul class="cv-list cv-list--plain">
    <li class="cv-list__item">Currently signed in to 43 different Slack teams</li>
  </ul>
</section>
