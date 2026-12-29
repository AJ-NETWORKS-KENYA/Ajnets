const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.resolve(__dirname, '..');
const DIST = path.join(ROOT, 'dist');
const CONTENT = path.join(ROOT, 'src', 'content');

const EXPECTED_DIST_HTML = [
  'index.html',
  '404.html',
  'elements/elements.html',
  'company/about-us.html',
  'company/book-consultation.html',
  'company/faq.html',
  'company/privacy.html',
  'company/responsible-disclosure.html',
  'company/terms.html',
  'services/services.html',
  'services/cybersecurity.html',
  'services/networking.html',
  'services/performance-seo.html',
  'services/software-engineering.html',
  'services/technology-strategy.html',
  'portfolio/client-success.html',
  'portfolio/case-study-audiophile.html',
  'portfolio/case-study-bada.html',
  'portfolio/case-study-crappo.html',
  'portfolio/case-study-greenremedies.html',
  'portfolio/case-study-racnyali.html',
  'portfolio/case-study-sgss.html',
  'portfolio/case-study-transitflow.html',
  'insights/insights.html',
  'insights/post.html',
];

test('Astro Architecture & Build Verification Suite', async (t) => {
  await t.test('Content Collections JSON entries exist and have required SEO fields', () => {
    const collections = ['system', 'company', 'services', 'caseStudies', 'insights'];
    let totalEntries = 0;

    for (const col of collections) {
      const colDir = path.join(CONTENT, col);
      assert.ok(fs.existsSync(colDir), `Missing content collection directory: ${col}`);
      const files = fs.readdirSync(colDir).filter((f) => f.endsWith('.json'));
      for (const file of files) {
        totalEntries++;
        const raw = fs.readFileSync(path.join(colDir, file), 'utf-8');
        const data = JSON.parse(raw);
        assert.ok(data.slug, `[${col}/${file}] missing slug`);
        assert.ok(data.title && data.title.length >= 10, `[${col}/${file}] invalid title`);
        assert.ok(data.description && data.description.length >= 30, `[${col}/${file}] invalid description`);
        assert.ok(data.canonicalUrl && data.canonicalUrl.startsWith('https://www.ajnetworks.co'), `[${col}/${file}] invalid canonicalUrl (expected https://www.ajnetworks.co)`);
        assert.ok(data.bodyHtml && data.bodyHtml.length > 0, `[${col}/${file}] empty bodyHtml`);
      }
    }

    assert.strictEqual(totalEntries, 25, 'Expected exactly 25 content collection entries across all 5 collections');
  });

  await t.test('Astro static build (dist/) outputs all 25 HTML pages and static assets', () => {
    assert.ok(fs.existsSync(DIST), 'dist/ directory does not exist — run npm run build first');

    for (const relHtml of EXPECTED_DIST_HTML) {
      const fullPath = path.join(DIST, relHtml);
      assert.ok(fs.existsSync(fullPath), `Missing built HTML file: dist/${relHtml}`);
      const html = fs.readFileSync(fullPath, 'utf-8');
      assert.ok(html.includes('type="application/ld+json"'), `Missing JSON-LD in dist/${relHtml}`);
      assert.ok(html.includes('rel="canonical"'), `Missing canonical link in dist/${relHtml}`);
      assert.ok(html.includes('id="site-header"'), `Missing shared Header in dist/${relHtml}`);
      assert.ok(html.includes('id="site-footer"'), `Missing shared Footer in dist/${relHtml}`);
      assert.ok(html.includes('id="cookie-consent-banner"'), `Missing CookieConsent in dist/${relHtml}`);
    }

    const privacyHtml = fs.readFileSync(path.join(DIST, 'company', 'privacy.html'), 'utf-8');
    assert.ok(privacyHtml.includes('Metricool usage analytics'), 'Privacy policy does not disclose Metricool analytics');
    assert.ok(privacyHtml.includes('viewport dimensions'), 'Privacy policy does not describe Metricool data collection');

    const consentScript = fs.readFileSync(path.join(DIST, 'js', 'cookie-consent.js'), 'utf-8');
    assert.ok(consentScript.includes('metricool-tracker-script'), 'Built consent script does not include Metricool tracking');

    assert.ok(fs.existsSync(path.join(DIST, 'style.min.css')), 'Missing dist/style.min.css');
    assert.ok(fs.existsSync(path.join(DIST, 'sitemap.xml')), 'Missing dist/sitemap.xml');
    assert.ok(fs.existsSync(path.join(DIST, 'robots.txt')), 'Missing dist/robots.txt');
  });

  await t.test('vercel.json rewrites map cleanly to generated dist/ HTML targets', () => {
    const vercelConfig = JSON.parse(fs.readFileSync(path.join(ROOT, 'vercel.json'), 'utf-8'));
    for (const rule of vercelConfig.rewrites) {
      const targetHtml = path.join(DIST, `${rule.destination.replace(/^\//, '')}.html`);
      assert.ok(
        fs.existsSync(targetHtml),
        `Rewrite ${rule.source} -> ${rule.destination} points to missing ${targetHtml}`
      );
    }

    const contentSecurityPolicy = vercelConfig.headers
      .flatMap((rule) => rule.headers)
      .find((header) => header.key === 'Content-Security-Policy')?.value;
    assert.ok(contentSecurityPolicy?.includes('https://tracker.metricool.com'), 'CSP does not allow the Metricool tracker script');
  });

  await t.test('About Us page has clean Bootstrap grid nesting and zero stock template artifacts', () => {
    const aboutHtml = fs.readFileSync(path.join(DIST, 'company', 'about-us.html'), 'utf-8');
    assert.ok(!aboutHtml.includes('Glorious Years'), 'About Us still contains stock template counter "Glorious Years"');
    assert.ok(!aboutHtml.includes('data-to="330"'), 'About Us still contains stock template counter 330');
    assert.ok(!aboutHtml.includes('data-to="850"'), 'About Us still contains stock template counter 850');
    assert.ok(!aboutHtml.includes('Sarah Kimani'), 'About Us still contains commented-out dummy team member');
    assert.ok(!aboutHtml.includes('We hire and build your own remote dedicated development'), 'About Us still contains stock template copy');
    assert.ok(aboutHtml.includes('object-fit: cover'), 'About Us leadership portrait missing circular aspect-ratio styling');
    assert.ok(aboutHtml.includes('/images/abraham-john.jpg'), 'About Us is missing the current founder headshot');
    assert.ok(!aboutHtml.includes('/images/Member1.webp'), 'About Us still references the previous founder headshot');
    assert.ok(aboutHtml.includes('https://aj.ajnetworks.co'), 'About Us is missing the founder portfolio link');
    assert.ok(aboutHtml.includes('mailto:abraham@ajnetworks.co'), 'About Us is missing the founder email');
    assert.ok(!aboutHtml.includes('mailto:abrahamjohn@ajnetworks.co'), 'About Us still references the previous founder email');
    assert.ok(fs.existsSync(path.join(DIST, 'images', 'abraham-john.jpg')), 'Built site is missing the founder headshot asset');
  });

  await t.test('Open Graph & Twitter social metadata and PNG asset are valid across all 25 pages', () => {
    const expectedOgImage = 'https://www.ajnetworks.co/images/og/ajnetworks-open-graph.png';
    const expectedOgAlt = 'AJNETWORKS — Connectivity, Innovation, Technology';
    const ogAssetPath = path.join(DIST, 'images', 'og', 'ajnetworks-open-graph.png');

    assert.ok(fs.existsSync(ogAssetPath), 'Missing built OG image at dist/images/og/ajnetworks-open-graph.png');
    const stat = fs.statSync(ogAssetPath);
    assert.ok(stat.size > 0 && stat.size < 500 * 1024, `OG image must be < 500 KB, got ${stat.size} bytes`);

    const countTag = (html, attr, key) => {
      const escaped = key.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
      const re = new RegExp(`<meta[^>]*${attr}="${escaped}"[^>]*>`, 'gi');
      return html.match(re) || [];
    };

    const getMetaContent = (tag) => {
      const m = tag.match(/content="([^"]*)"/i);
      return m ? m[1] : null;
    };

    const requiredOgProps = [
      'og:type',
      'og:url',
      'og:title',
      'og:description',
      'og:image',
      'og:image:width',
      'og:image:height',
      'og:image:alt',
      'og:site_name',
    ];
    const requiredTwitterNames = [
      'twitter:card',
      'twitter:title',
      'twitter:description',
      'twitter:image',
      'twitter:image:alt',
    ];

    for (const relHtml of EXPECTED_DIST_HTML) {
      const html = fs.readFileSync(path.join(DIST, relHtml), 'utf-8');
      assert.ok(!html.includes('og-home.webp'), `Stale og-home.webp reference remains in dist/${relHtml}`);

      for (const prop of requiredOgProps) {
        const matches = countTag(html, 'property', prop);
        assert.strictEqual(matches.length, 1, `Expected exactly 1 ${prop} tag in dist/${relHtml}, found ${matches.length}`);
      }
      for (const name of requiredTwitterNames) {
        const matches = countTag(html, 'name', name);
        assert.strictEqual(matches.length, 1, `Expected exactly 1 ${name} tag in dist/${relHtml}, found ${matches.length}`);
      }

      const ogImage = getMetaContent(countTag(html, 'property', 'og:image')[0]);
      const twImage = getMetaContent(countTag(html, 'name', 'twitter:image')[0]);
      const ogUrl = getMetaContent(countTag(html, 'property', 'og:url')[0]);
      const ogSite = getMetaContent(countTag(html, 'property', 'og:site_name')[0]);
      const ogWidth = getMetaContent(countTag(html, 'property', 'og:image:width')[0]);
      const ogHeight = getMetaContent(countTag(html, 'property', 'og:image:height')[0]);
      const ogAlt = getMetaContent(countTag(html, 'property', 'og:image:alt')[0]);
      const twCard = getMetaContent(countTag(html, 'name', 'twitter:card')[0]);
      const twAlt = getMetaContent(countTag(html, 'name', 'twitter:image:alt')[0]);

      assert.ok(ogImage && ogImage.startsWith('https://www.ajnetworks.co/'), `og:image must use https://www.ajnetworks.co/ in dist/${relHtml}`);
      assert.ok(twImage && twImage.startsWith('https://www.ajnetworks.co/'), `twitter:image must use https://www.ajnetworks.co/ in dist/${relHtml}`);
      assert.ok(ogUrl && ogUrl.startsWith('https://www.ajnetworks.co/'), `og:url must use https://www.ajnetworks.co/ in dist/${relHtml}`);
      assert.strictEqual(ogSite, 'AJNETWORKS', `Unexpected og:site_name in dist/${relHtml}`);
      assert.strictEqual(ogWidth, '1200', `Unexpected og:image:width in dist/${relHtml}`);
      assert.strictEqual(ogHeight, '630', `Unexpected og:image:height in dist/${relHtml}`);
      assert.strictEqual(ogAlt, expectedOgAlt, `Unexpected og:image:alt in dist/${relHtml}`);
      assert.strictEqual(twCard, 'summary_large_image', `Unexpected twitter:card in dist/${relHtml}`);
      assert.strictEqual(twAlt, expectedOgAlt, `Unexpected twitter:image:alt in dist/${relHtml}`);
    }

    const homeHtml = fs.readFileSync(path.join(DIST, 'index.html'), 'utf-8');
    assert.strictEqual(getMetaContent(countTag(homeHtml, 'property', 'og:type')[0]), 'website');
    assert.strictEqual(getMetaContent(countTag(homeHtml, 'property', 'og:title')[0]), 'AJNETWORKS');
    assert.strictEqual(
      getMetaContent(countTag(homeHtml, 'property', 'og:description')[0]),
      'Technology decisions that move businesses forward'
    );
    assert.strictEqual(getMetaContent(countTag(homeHtml, 'property', 'og:image')[0]), expectedOgImage);
    assert.strictEqual(getMetaContent(countTag(homeHtml, 'name', 'twitter:title')[0]), 'AJNETWORKS');
    assert.strictEqual(
      getMetaContent(countTag(homeHtml, 'name', 'twitter:description')[0]),
      'Technology decisions that move businesses forward'
    );
    assert.strictEqual(getMetaContent(countTag(homeHtml, 'name', 'twitter:image')[0]), expectedOgImage);
  });

  await t.test('Favicon PNGs exist, hero image is eager, 404 canonical is valid, and legacy og-home.svg is removed', () => {
    const homeHtml = fs.readFileSync(path.join(DIST, 'index.html'), 'utf-8');
    assert.ok(homeHtml.includes('href="/images/favicon-96x96.png"'), 'Homepage missing favicon-96x96.png link');
    assert.ok(homeHtml.includes('href="/images/apple-touch-icon.png"'), 'Homepage missing apple-touch-icon.png link');
    assert.ok(!homeHtml.includes('favicon-96x96.webp'), 'Stale favicon-96x96.webp reference remains');
    assert.ok(!homeHtml.includes('apple-touch-icon.webp'), 'Stale apple-touch-icon.webp reference remains');
    assert.ok(fs.existsSync(path.join(DIST, 'images', 'favicon-96x96.png')), 'Missing dist/images/favicon-96x96.png');
    assert.ok(fs.existsSync(path.join(DIST, 'images', 'apple-touch-icon.png')), 'Missing dist/images/apple-touch-icon.png');

    const heroImgMatch = homeHtml.match(/<img[^>]*slide1-home1\.webp[^>]*>/i);
    assert.ok(heroImgMatch, 'Homepage hero img not found');
    assert.ok(!/loading="lazy"/i.test(heroImgMatch[0]), 'Homepage hero img must not use loading="lazy"');

    const notFoundHtml = fs.readFileSync(path.join(DIST, '404.html'), 'utf-8');
    assert.ok(!notFoundHtml.includes('href="https://www.ajnetworks.co/faq" rel="canonical"'), '404.html canonical must not point to /faq');
    assert.ok(!notFoundHtml.includes('href="https://ajnetworks.co/faq" rel="canonical"'), '404.html canonical must not point to /faq');
    assert.ok(!fs.existsSync(path.join(ROOT, 'public', 'images', 'og-home.svg')), 'Unused public/images/og-home.svg should be removed');
  });

  await t.test('Canonical domain consistency (www), apex-to-www redirect rule, and LinkedIn Insight Tag', () => {
    const astroConfig = fs.readFileSync(path.join(ROOT, 'astro.config.mjs'), 'utf-8');
    assert.ok(astroConfig.includes("site: 'https://www.ajnetworks.co'"), 'astro.config.mjs site must be https://www.ajnetworks.co');

    const sitemap = fs.readFileSync(path.join(DIST, 'sitemap.xml'), 'utf-8');
    assert.ok(!sitemap.includes('https://ajnetworks.co/'), 'sitemap.xml must not contain non-www URLs');
    assert.ok(sitemap.includes('https://www.ajnetworks.co/'), 'sitemap.xml must use https://www.ajnetworks.co/');

    const robots = fs.readFileSync(path.join(DIST, 'robots.txt'), 'utf-8');
    assert.ok(robots.includes('Sitemap: https://www.ajnetworks.co/sitemap.xml'), 'robots.txt must reference www sitemap');

    const vercelConfig = JSON.parse(fs.readFileSync(path.join(ROOT, 'vercel.json'), 'utf-8'));
    const apexRedirect = (vercelConfig.redirects || []).find(
      (r) => r.permanent === true && Array.isArray(r.has) && r.has.some((h) => h.type === 'host' && h.value === 'ajnetworks.co')
    );
    assert.ok(apexRedirect && apexRedirect.destination.startsWith('https://www.ajnetworks.co'), 'vercel.json must permanently redirect apex ajnetworks.co to www');

    const homeHtml = fs.readFileSync(path.join(DIST, 'index.html'), 'utf-8');
    assert.ok(!homeHtml.includes('YOUR_LINKEDIN_PID'), 'Homepage must not contain YOUR_LINKEDIN_PID placeholder');
    assert.ok(!homeHtml.includes('_linkedin_partner_id'), 'Homepage must not inline unconditional LinkedIn Insight Tag');
    assert.ok(!homeHtml.includes('px.ads.linkedin.com/collect/?pid=11642785'), 'Homepage must not emit unconditional LinkedIn noscript pixel');

    const consentScript = fs.readFileSync(path.join(DIST, 'js', 'cookie-consent.js'), 'utf-8');
    assert.ok(consentScript.includes('linkedin-insight-script'), 'Built consent script missing LinkedIn loader');
    assert.ok(consentScript.includes('11642785'), 'Built consent script missing verified LinkedIn Partner ID 11642785');
  });
});

