---
layout: home
title: ""
description: "Learn platform engineering by running a real platform. Free, open-source tools and lessons that run on your own laptop with Docker."
---

<div class="hero-layout">
  <section class="hero-copy">
    <h1>Learn platform engineering by running a real platform.</h1>
    <p class="problem-statement">
      Free, open-source tools and lessons that run on your own laptop. Send a deployment event,
      then a failed one, and watch the delivery numbers change.
    </p>
    <a href="https://dojo.ufawkes.dev/lesson.html?src=white-belt/module-02-dora-metrics/lab-01/instructions.md" class="cta-button" target="_blank" rel="noopener noreferrer">Start the 25-minute lab →</a>
    <a href="#stack-family" class="cta-button cta-button--secondary">See the stacks ↓</a>
    <p>You need Git, Docker, make and curl, and about 4 GB of free memory. No sign-up.</p>
  </section>

</div>

<section class="try-now">
  <h2>What you do in the first lab</h2>
  <p>Start a working metrics stack, <a href="{{ '/obs/' | relative_url }}">uFawkesObs</a>, on your laptop. Open its delivery dashboard, send it events with <code>curl</code>, and see which numbers move and why. A script checks your work at the end.</p>
  <p>Got stuck? <a href="https://github.com/uFawkes/uFawkesDojo/issues" target="_blank" rel="noopener noreferrer">Tell us where</a>. That's how the lab gets better.</p>
</section>

<h2 id="stack-family">The stacks you learn on</h2>

<section class="stack-grid" aria-label="uFawkes stack family">
  <article class="stack-card">
    <h3><a class="stack-link" href="{{ '/obs/' | relative_url }}">👁️ Obs</a></h3>
    <p>Metrics, logs and traces in Grafana, with the five DORA delivery metrics.</p>
    <p>In the Dojo: Modules 2 and 13 to 16.</p>
    <p><a href="https://github.com/uFawkes/uFawkesObs" target="_blank" rel="noopener noreferrer">View on GitHub →</a></p>
  </article>
  <article class="stack-card">
    <h3><a class="stack-link" href="{{ '/devx/' | relative_url }}">🧭 DevX</a></h3>
    <p>A developer portal and ready-made project templates.</p>
    <p>In the Dojo: Modules 1, 3 and 4, and with Pipe in 5 to 8.</p>
    <p><a href="https://github.com/uFawkes/uFawkesDevX" target="_blank" rel="noopener noreferrer">View on GitHub →</a></p>
  </article>
  <article class="stack-card">
    <h3><a class="stack-link" href="{{ '/pipe/' | relative_url }}">🔁 Pipe</a></h3>
    <p>Build pipelines that test, scan and publish your code.</p>
    <p>In the Dojo: Modules 5 to 8.</p>
    <p><a href="https://github.com/uFawkes/uFawkesPipe" target="_blank" rel="noopener noreferrer">View on GitHub →</a></p>
  </article>
  <article class="stack-card">
    <h3><a class="stack-link" href="{{ '/ai/' | relative_url }}">🤖 AI</a></h3>
    <p>A starting point for working with coding agents: rules, checks and a contained workspace.</p>
    <p>In the Dojo: Module 0.</p>
    <p><a href="https://github.com/uFawkes/uFawkesAI" target="_blank" rel="noopener noreferrer">View on GitHub →</a></p>
  </article>
</section>

<section class="dojo-callout">
  <h2>The Fawkes Dojo</h2>
  <p>14 labs in 13 modules, from your first platform to handling an incident. They run on your own machine with Docker.</p>
  <a href="https://dojo.ufawkes.dev/" class="cta-button" target="_blank" rel="noopener noreferrer">See all the lessons →</a>
</section>

<section class="dojo-callout">
  <h2>Ready for the whole platform?</h2>
  <p>The Fawkes platform puts these ideas together on Kubernetes. It's early: an example service goes from a commit to staging in one run, and production use isn't covered yet. You can try it on your laptop.</p>
  <a href="{{ '/fawkes/' | relative_url }}" class="cta-button cta-button--secondary">See the Fawkes platform →</a>
</section>

## DORA AI Capabilities

<p><strong>Where each stack fits DORA's seven AI capabilities.</strong> The capabilities come from the <a href="https://dora.dev/research/2025/ai-capabilities-model/" target="_blank" rel="noopener noreferrer">DORA AI Capabilities Model</a>. Matching them to stacks is our own view, not DORA's.</p>

<section class="capability-map" aria-label="DORA AI capabilities by stack">
  <article class="capability-map__row">
    <div class="capability-map__capability">
      <h3>1. Clear + communicated AI stance</h3>
      <p>Define and communicate how your organization uses AI in software development.</p>
    </div>
    <div class="capability-map__stacks">
      <a href="{{ '/devx/' | relative_url }}" class="badge badge--live">DevX</a>
    </div>
  </article>
  <article class="capability-map__row">
    <div class="capability-map__capability">
      <h3>2. Healthy data ecosystems</h3>
      <p>Ensure your telemetry, metrics, and operational data are structured and accessible.</p>
    </div>
    <div class="capability-map__stacks">
      <a href="{{ '/obs/' | relative_url }}" class="badge badge--live">Obs</a>
    </div>
  </article>
  <article class="capability-map__row">
    <div class="capability-map__capability">
      <h3>3. AI-accessible internal data</h3>
      <p>Make your platform data consumable by AI tools and agents for better insights.</p>
    </div>
    <div class="capability-map__stacks">
      <a href="{{ '/obs/' | relative_url }}" class="badge badge--live">Obs</a>
    </div>
  </article>
  <article class="capability-map__row">
    <div class="capability-map__capability">
      <h3>4. Quality internal platform</h3>
      <p>Build a reliable, self-service platform that reduces cognitive load for developers.</p>
    </div>
    <div class="capability-map__stacks">
      <a href="{{ '/devx/' | relative_url }}" class="badge badge--live">DevX</a>
      <a href="{{ '/pipe/' | relative_url }}" class="badge badge--live">Pipe</a>
    </div>
  </article>
  <article class="capability-map__row">
    <div class="capability-map__capability">
      <h3>5. User-centric focus</h3>
      <p>Prioritize developer experience and measure satisfaction across your platform.</p>
    </div>
    <div class="capability-map__stacks">
      <a href="{{ '/devx/' | relative_url }}" class="badge badge--live">DevX</a>
    </div>
  </article>
  <article class="capability-map__row">
    <div class="capability-map__capability">
      <h3>6. Strong version control practices</h3>
      <p>Enforce trunk-based development, code review, and automated testing workflows.</p>
    </div>
    <div class="capability-map__stacks">
      <a href="{{ '/pipe/' | relative_url }}" class="badge badge--live">Pipe</a>
    </div>
  </article>
  <article class="capability-map__row">
    <div class="capability-map__capability">
      <h3>7. Working in small batches</h3>
      <p>Enable frequent, small deployments with fast feedback loops and rollback capabilities.</p>
    </div>
    <div class="capability-map__stacks">
      <a href="{{ '/pipe/' | relative_url }}" class="badge badge--live">Pipe</a>
      <a href="{{ '/obs/' | relative_url }}" class="badge badge--live">Obs</a>
    </div>
  </article>
</section>

<section class="email-capture" aria-labelledby="notify-title">
  <h2 id="notify-title">Stay updated</h2>
  <p>Get notified when a new lesson or release is out.</p>
  <iframe
    src="https://tally.so/embed/ODbbpR?alignLeft=1&hideTitle=1&transparentBackground=1"
    title="Stay updated"
    width="100%"
    height="290"
    loading="lazy"
    sandbox="allow-forms allow-scripts"
    referrerpolicy="no-referrer"></iframe>
</section>

<section class="research-section">
  <h2>The research we work from</h2>
  <p>These shape what we teach and measure:</p>
  <ul>
    <li><a href="https://dora.dev/research/2025" target="_blank" rel="noopener noreferrer">DORA 2025 State of AI-Assisted Software Development</a> — AI as amplifier, 7 AI Capabilities</li>
    <li><a href="https://dora.dev/research/2025/ai-capabilities-model/" target="_blank" rel="noopener noreferrer">DORA AI Capabilities Model</a> — 7 foundational practices that amplify AI benefits</li>
    <li><a href="https://cloud.google.com/resources/content/dora-roi-of-ai-assisted-software-development" target="_blank" rel="noopener noreferrer">DORA ROI of AI-Assisted Software Development 2026</a> — Framework for measuring AI investment returns</li>
    <li><a href="https://tag-app-delivery.cncf.io/whitepapers/platforms" target="_blank" rel="noopener noreferrer">CNCF Platforms White Paper</a> — Internal developer platform best practices</li>
    <li><a href="https://tag-app-delivery.cncf.io/whitepapers/platform-eng-maturity-model" target="_blank" rel="noopener noreferrer">CNCF Platform Engineering Maturity Model</a> — 5 aspects × 4 levels maturity framework</li>
    <li><a href="https://www.microsoft.com/en-us/research/publication/the-space-of-developer-productivity-theres-more-to-it-than-you-think/" target="_blank" rel="noopener noreferrer">SPACE Framework</a> — Holistic developer productivity measurement</li>
  </ul>
</section>

<p class="maintainer-bio">Built by <a href="https://github.com/paruff">@paruff</a> · <a href="https://www.linkedin.com/in/paruff/">LinkedIn</a> — 20+ years in platform engineering, CI/CD, and developer experience. Building uFawkes so people can learn platform work by running it.</p>
