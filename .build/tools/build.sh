#!/bin/bash
# Generates the portfolio's HTML pages. Usage: build.sh <site-folder>
set -e
OUT="$1"
# Short fingerprint of the stylesheet and script. Pages link them as style.css?v=...; when either file
# changes, the address changes, so a browser can never pair a new page with stale saved files.
VER=$(cat "$OUT/css/style.css" "$OUT/js/main.js" | md5 -q | cut -c1-8)

cur() { [ "$1" = "$2" ] && printf ' aria-current="page"'; true; }
back() { [ -n "$1" ] && printf '\n    <a class="nav-back" href="%s" aria-label="Back to %s"><svg aria-hidden="true"><use href="#i-prev"/></svg><span class="nav-back-full">%s</span><span class="nav-back-short">Back</span></a>' "$1" "$2" "$2"; true; }

page_head() { # 1 title, 2 description, 3 active nav (home|work|contact|none), 4 body class
cat <<EOF
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>$1</title>
<meta name="claude:viewport-fit-sides" content="cover">
<meta name="description" content="$2">
<meta property="og:title" content="$1">
<meta property="og:description" content="$2">
<meta property="og:type" content="website">
<!-- Link-preview cover (full address so previews work in texts, LinkedIn and email) -->
<meta property="og:image" content="https://raw.githubusercontent.com/lilygiselle05/Portfolio-LilyBrown/main/images/og-cover.jpg">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:image:alt" content="Lily Brown Portfolio: Digital Marketing, Content Strategy, Social Media">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:image" content="https://raw.githubusercontent.com/lilygiselle05/Portfolio-LilyBrown/main/images/og-cover.jpg">
<link rel="icon" type="image/png" sizes="32x32" href="images/favicon-32.png">
<link rel="icon" type="image/png" sizes="512x512" href="images/favicon-512.png">
<link rel="apple-touch-icon" href="images/apple-touch-icon.png">
<script>if (!('onpagereveal' in window)) document.documentElement.classList.add('no-vt');</script>
<!-- Loading screen: the full intro plays on every fresh load (typed address, refresh, link from another site).
     Moving between pages inside the site skips it and cross-fades instead. Skipped when animations are turned off. -->
<script>try { (function (h) { if (matchMedia('(prefers-reduced-motion: reduce)').matches) return; var nav = performance.getEntriesByType('navigation')[0]; var type = nav ? nav.type : 'navigate'; var inSite = type === 'back_forward' || (type === 'navigate' && document.referrer.indexOf(location.origin + '/') === 0); if (!inSite) { h.classList.add('lb-loading'); } else { h.classList.add('lb-loading', 'lb-loading-quick'); addEventListener('pagereveal', function (e) { if (e.viewTransition) h.classList.remove('lb-loading', 'lb-loading-quick'); }); } })(document.documentElement); } catch (e) {}</script>
<!-- Loads the next page in the background when a visitor hovers a link, so it opens instantly (Chrome/Edge) -->
<script type="speculationrules">{"prerender":[{"where":{"and":[{"selector_matches":"a[href\$='.html']"},{"not":{"selector_matches":"[target=_blank]"}}]},"eagerness":"moderate"}]}</script>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter+Tight:wght@400;500;600;700;800&family=Jost:wght@700&family=Nothing+You+Could+Do&family=Pinyon+Script&family=Rock+Salt&display=block">
<link rel="stylesheet" href="css/style.css?v=$VER">
</head>
<body class="$4">

<div class="intro-screen" aria-hidden="true">
  <div class="loader-inner">
    <img class="loader-logo" src="images/logo.png" alt="" width="240" height="243">
    <p class="loader-name">Lily Brown</p>
    <p class="loader-sub">Digital Marketing Portfolio</p>
    <span class="loader-bar"><i></i></span>
  </div>
</div>

<!-- Icon sprite: double chevrons + star -->
<svg class="sprite" aria-hidden="true" focusable="false">
  <symbol id="i-next" viewBox="0 0 24 24"><path d="M4.5 4.5 12 12l-7.5 7.5M12 4.5l7.5 7.5-7.5 7.5" fill="none" stroke="currentColor" stroke-width="2.8"/></symbol>
  <symbol id="i-prev" viewBox="0 0 24 24"><path d="M19.5 4.5 12 12l7.5 7.5M12 4.5 4.5 12l7.5 7.5" fill="none" stroke="currentColor" stroke-width="2.8"/></symbol>
  <symbol id="i-down" viewBox="0 0 24 24"><path d="M5 8.5l7 7 7-7" fill="none" stroke="currentColor" stroke-width="2.8"/></symbol>
  <symbol id="i-linkedin" viewBox="0 0 24 24"><path fill="currentColor" fill-rule="evenodd" d="M4.5 2h15A2.5 2.5 0 0 1 22 4.5v15a2.5 2.5 0 0 1-2.5 2.5h-15A2.5 2.5 0 0 1 2 19.5v-15A2.5 2.5 0 0 1 4.5 2zM5.6 9.6V18h2.7V9.6H5.6zm1.35-4.3a1.55 1.55 0 1 0 0 3.1 1.55 1.55 0 0 0 0-3.1zM10.3 9.6V18H13v-4.4c0-1.3.6-2 1.6-2s1.5.7 1.5 2V18h2.7v-5c0-2.5-1.3-3.6-3.1-3.6-1.3 0-2.1.6-2.7 1.4V9.6h-2.7z"/></symbol>
  <symbol id="i-mail" viewBox="0 0 24 24"><path d="M3 5.5h18v13H3z M3.5 6l8.5 7 8.5-7" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></symbol>
  <symbol id="i-doc" viewBox="0 0 24 24"><path d="M6 2.5h8l4 4v15H6z M14 2.5v4h4 M9 11h6 M9 14.5h6 M9 18h4" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></symbol>
  <symbol id="i-star" viewBox="0 0 24 24"><path d="M12 .8l3.3 7.6 8.2.7-6.2 5.4 1.9 8.1L12 18.3l-7.2 4.3 1.9-8.1L.5 9.1l8.2-.7z" fill="currentColor"/></symbol>
</svg>

<a class="skip-link" href="#main">Skip to content</a>

<header class="nav">
  <div class="nav-inner">
    <a class="nav-logo" href="index.html" aria-label="Lily Brown, home">
      <img src="images/logo.png" alt="" width="240" height="243">
    </a>$(back "$6" "$7")
    <button class="nav-toggle" type="button" aria-expanded="false" aria-controls="nav-links">
      <span class="nav-toggle-bars" aria-hidden="true"></span>Menu
    </button>
    <nav class="nav-links" id="nav-links" aria-label="Main">
      <a href="index.html"$(cur home "$3")>Home</a>
      <a href="about.html"$(cur about "$3")>About</a>
      <div class="nav-item has-menu">
        <a href="work.html"$(cur work "$3")>My Work</a>
        <button class="submenu-toggle" type="button" aria-expanded="false" aria-controls="work-menu" aria-label="Show My Work pages"><svg aria-hidden="true"><use href="#i-down"/></svg></button>
        <ul class="submenu" id="work-menu">
          <li><a href="experience.html"$(cur exp "$5")>Marketing Experience</a></li>
          <li class="submenu-sub"><a href="kme-digital.html"$(cur kme "$5")>KME.Digital</a></li>
          <li class="submenu-sub"><a href="jmu-student-life.html"$(cur sli "$5")>JMU Student Life</a></li>
          <li class="submenu-sub"><a href="jmu-akpsi.html"$(cur akpsi "$5")>JMU AKPsi</a></li>
          <li><a href="course-projects.html"$(cur course "$5")>Course Projects</a></li>
          <li class="submenu-sub"><a href="case-mercy-house.html"$(cur mercy "$5")>Mercy House Case Study</a></li>
          <li class="submenu-sub"><a href="case-shenandoah.html"$(cur shen "$5")>Shenandoah Caverns Case Study</a></li>
          <li><a href="passion-projects.html"$(cur passion "$5")>Passion Projects</a></li>
        </ul>
      </div>
      <a href="contact.html"$(cur contact "$3")>Contact</a>
      <a href="Lily-Brown-Resume.pdf" target="_blank" rel="noopener">Resume</a>
            <a class="nav-icon" href="https://linkedin.com/in/lily-brown-34a058336" target="_blank" rel="noopener" aria-label="LinkedIn"><svg aria-hidden="true"><use href="#i-linkedin"/></svg><span class="nav-icon-label">LinkedIn</span></a>
    </nav>
  </div>
</header>

<main id="main">
EOF
}

page_foot() { # 1 = "lightbox" on pages with work samples
cat <<'EOF'
</main>

<footer class="footer">
  <div class="wrap">© 2026 Lily Brown</div>
</footer>
EOF
if [ "$1" = "lightbox" ]; then
cat <<'EOF'

<!-- Full-size viewer for work samples -->
<dialog class="lightbox" id="lightbox" aria-label="Work sample">
  <button class="lb-close" type="button" aria-label="Close">&times;</button>
  <button class="lb-nav lb-prev" type="button" aria-label="Previous"><svg aria-hidden="true"><use href="#i-prev"/></svg></button>
  <figure class="lb-figure">
    <img id="lb-img" alt="">
    <video id="lb-video" controls playsinline loop hidden></video>
    <figcaption class="lb-cap">
      <span class="lb-count" id="lb-count"></span>
      <span class="lb-kicker" id="lb-kicker"></span>
      <span class="lb-title" id="lb-title"></span>
      <span class="lb-desc" id="lb-desc"></span>
      <span class="lb-goal" id="lb-goal" hidden></span>
      <span class="lb-tools" id="lb-tools"></span>
      <span class="lb-link" id="lb-link" hidden><a href="#" target="_blank" rel="noopener"></a></span>
    </figcaption>
  </figure>
  <button class="lb-nav lb-next" type="button" aria-label="Next"><svg aria-hidden="true"><use href="#i-next"/></svg></button>
</dialog>
EOF
fi
cat <<EOF

<script src="js/main.js?v=$VER"></script>
</body>
</html>
EOF
}

# ======================= HOME =======================
{ page_head "Lily Brown Portfolio" "Digital marketing, content strategy and social media portfolio of Lily Brown, marketing student at James Madison University (May 2027)." home "page-home"
cat <<'EOF'
<section class="home-intro lace">
    <div class="intro wrap">
      <ul class="tags" aria-label="Highlights">
        <li>Digital Marketing</li>
        <li>Creative Strategy</li>
        <li>May 2027 Grad</li>
      </ul>
      <div class="intro-card">
        <div class="intro-text">
          <h1 class="intro-name"><span class="sr-only">Lily Brown</span><span class="script halo" aria-hidden="true">Lily</span><span class="intro-last" aria-hidden="true">Brown</span></h1>
          <p class="intro-bio"><b>Senior at James Madison University</b> studying Marketing with a concentration in <b>Digital Marketing.</b> I blend <b>creativity and strategy</b> to build content that connects brands with their audiences.</p>
          <a class="teaser" href="#numbers" aria-label="See my results: 390%+ engagement growth, 176K+ Instagram views, 60%+ impression growth">
            <span class="teaser-stat"><b>390%+</b><span>engagement growth</span></span>
            <span class="teaser-stat"><b>176K+</b><span>Instagram views</span></span>
            <span class="teaser-stat"><b>60%+</b><span>impression growth</span></span>
            <span class="teaser-more">See my results <svg aria-hidden="true"><use href="#i-down"/></svg></span>
          </a>
          <div class="btn-row">
            <a class="btn btn-pink" href="work.html">Explore my work <svg aria-hidden="true"><use href="#i-next"/></svg></a>
            <a class="btn btn-outline" href="contact.html">Contact me <svg aria-hidden="true"><use href="#i-next"/></svg></a>
          </div>
        </div>
        <div class="intro-side">
          <figure class="photo-frame intro-photo">
            <img src="images/headshot.jpg" alt="Portrait of Lily Brown" width="900" height="1200">
          </figure>
          <a class="teaser-more intro-about" href="about.html">About me <svg aria-hidden="true"><use href="#i-next"/></svg></a>
        </div>
      </div>
    </div>
</section>

<!-- EDIT: headline numbers. Each tile links to the page with the full results. -->
<section class="numbers" id="numbers" aria-labelledby="numbers-title">
  <div class="wrap">
    <h2 class="featured-title" id="numbers-title"><span class="script halo">By the</span> <span class="featured-word">Numbers</span></h2>
    <ul class="numbers-grid">
      <li><a class="ntile" href="kme-digital.html#results"><b>390%+</b><span class="ntile-label">engagement growth</span><span class="ntile-src">KME.Digital</span></a></li>
      <li><a class="ntile" href="kme-digital.html#results"><b>60%+</b><span class="ntile-label">impression growth</span><span class="ntile-src">KME.Digital</span></a></li>
      <li><a class="ntile" href="kme-digital.html#results"><b>230%+</b><span class="ntile-label">audience growth</span><span class="ntile-src">KME.Digital</span></a></li>
      <li><a class="ntile" href="jmu-akpsi.html"><b>176K+</b><span class="ntile-label">Instagram views in 90 days</span><span class="ntile-src">JMU Alpha Kappa Psi</span></a></li>
      <li><a class="ntile" href="jmu-akpsi.html"><b>325%+</b><span class="ntile-label">Instagram view growth</span><span class="ntile-src">JMU Alpha Kappa Psi</span></a></li>
      <li><a class="ntile" href="jmu-akpsi.html"><b>260%+</b><span class="ntile-label">Instagram viewer growth</span><span class="ntile-src">JMU Alpha Kappa Psi</span></a></li>
    </ul>
    <p class="numbers-next"><a class="teaser-more" href="#explore">See my work <svg aria-hidden="true"><use href="#i-down"/></svg></a></p>
  </div>
</section>

<section class="explore" id="explore" aria-labelledby="explore-title">
  <div class="wrap">
    <h2 class="sr-only" id="explore-title">Explore the portfolio</h2>
    <div class="explore-grid">
      <article class="ecard">
        <div class="ecard-img"><img class="ecard-dim" src="images/about-card.jpg" alt="Lily posing in front of a waterfall on a hike" style="object-position:50% 50%" loading="lazy"></div>
        <div class="ecard-body">
          <h3>About<br>Me</h3>
          <p>Get to know me, my skills and my certifications.</p>
        </div>
        <a class="btn btn-pink btn-sm btn-framed ecard-btn" href="about.html" aria-label="Explore About Me">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
      </article>
      <article class="ecard">
        <div class="ecard-img"><img src="images/card-experience.jpg" alt="Laptop and iced matcha on a desk" style="object-position:50% 58%" loading="lazy"></div>
        <div class="ecard-body">
          <h3>Marketing<br>Experience</h3>
          <p>See my internship and campus marketing roles.</p>
        </div>
        <a class="btn btn-pink btn-sm btn-framed ecard-btn" href="experience.html" aria-label="Explore Marketing Experience">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
      </article>
      <article class="ecard">
        <div class="ecard-img"><img src="images/card-course.jpg" alt="Wilson Hall at James Madison University" style="object-position:50% 83%" loading="lazy"></div>
        <div class="ecard-body">
          <h3>Course<br>Projects</h3>
          <p>Explore campaigns, rebrands and business plans from class.</p>
        </div>
        <a class="btn btn-pink btn-sm btn-framed ecard-btn" href="course-projects.html" aria-label="Explore Course Projects">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
      </article>
      <article class="ecard">
        <div class="ecard-img"><img src="images/card-passion.jpg" alt="Collage materials spread across a table" style="object-position:50% 50%" loading="lazy"></div>
        <div class="ecard-body">
          <h3>Passion<br>Projects</h3>
          <p>Browse the creative work I make for fun.</p>
        </div>
        <a class="btn btn-pink btn-sm btn-framed ecard-btn" href="passion-projects.html" aria-label="Explore Passion Projects">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
      </article>
    </div>
    <div class="next next-light"><span>Next:</span><a href="about.html">About me <svg aria-hidden="true"><use href="#i-next"/></svg></a></div>
  </div>
</section>
EOF
page_foot; } > "$OUT/index.html"

# ======================= ABOUT =======================
{ page_head "About Me | Lily Brown" "About Lily Brown: JMU marketing student, skills, software and certifications." about "page-about" "" "index.html" "Home"
cat <<'EOF'
<section class="about lace" aria-labelledby="about-title">
  <div class="wrap">
    <div class="about-card">
      <div class="about-left">
        <h1 class="about-title" id="about-title"><span class="script halo">About</span> <span class="about-me">Me</span></h1>
        <div class="about-photo">
          <figure class="photo-frame"><img src="images/headshot.jpg" alt="Portrait of Lily Brown" width="900" height="1200"></figure>
          <div class="sticker" aria-hidden="true">
            <p class="sticker-hello">Hello</p>
            <p class="sticker-my">My name is</p>
            <p class="sticker-name">Lily<br>Brown</p>
          </div>
          <svg class="star star-1" aria-hidden="true"><use href="#i-star"/></svg>
          <svg class="star star-2" aria-hidden="true"><use href="#i-star"/></svg>
          <svg class="star star-3" aria-hidden="true"><use href="#i-star"/></svg>
        </div>
      </div>

      <div class="about-right">
        <div class="about-copy">
          <p>I'm a senior at James Madison University, <b>graduating in May 2027</b> with a Bachelor of Business Administration in <b>Marketing</b> and a concentration in <b>Digital Marketing.</b></p>
          <p>I thrive in environments that <b>encourage creativity, problem-solving, and new challenges.</b> I enjoy exploring <b>different ideas, learning new skills, and finding creative solutions that bring projects to life.</b></p>
          <p>I've always had a passion for <b>social media, marketing strategy, and digital design.</b> Over time, I've developed my own creative perspective while learning how to <b>adapt my approach to different brands, audiences, and goals.</b></p>
          <p>Throughout my portfolio, you'll see how I bring that balance of creativity and strategy into my work.</p>
        </div>

        <h2 class="skills-title"><span>Skills &amp; Certifications</span></h2>
        <h3 class="rule-title"><span>Software</span></h3>
        <ul class="software">
          <li><span class="icon"><img src="images/icons/ae.png" alt="" loading="lazy"></span>Adobe After Effects</li>
          <li><span class="icon"><img src="images/icons/ai.png" alt="" loading="lazy"></span>Adobe Illustrator</li>
          <li><span class="icon"><img src="images/icons/ps.png" alt="" loading="lazy"></span>Adobe Photoshop</li>
          <li><span class="icon"><img src="images/icons/id.png" alt="" loading="lazy"></span>Adobe InDesign</li>
          <li><span class="icon"><img src="images/icons/pr.png" alt="" loading="lazy"></span>Adobe Premiere Pro</li>
          <li><span class="icon icon-zoom"><img src="images/icons/finalcut.png" alt="" loading="lazy"></span>Final Cut Pro</li>
          <li><span class="icon"><img src="images/icons/capcut.png" alt="" loading="lazy"></span>CapCut</li>
          <li><span class="icon"><img src="images/icons/sproutsocial.png" alt="" loading="lazy"></span>Sprout Social</li>
        </ul>
      </div>

      <div class="about-lists">
        <h2 class="list-title"><span>Certifications</span></h2>
        <div class="two-col">
          <ul>
            <li><b>Adobe</b> Certified Professional in Visual Design
              <ul><li><b>Photoshop</b>, <b>InDesign</b>, <b>Illustrator</b></li></ul>
            </li>
            <li>HubSpot: <b>Social Media</b></li>
            <li>HubSpot: <b>Email Marketing</b></li>
          </ul>
          <ul>
            <li>HubSpot: <b>Digital Marketing</b></li>
            <li>Canva: <b>Graphic Design Essentials</b></li>
            <li>Canva: <b>Marketing</b> with Canva</li>
            <li>Terminus: <b>Account-Based</b> Marketing</li>
          </ul>
        </div>
        <h2 class="list-title"><span>Additional Skills &amp; Software</span></h2>
        <div class="two-col">
          <ul>
            <li>Figma</li>
            <li>Microsoft Office Suite</li>
            <li>ReadyMag</li>
            <li>Meta Creative Suite</li>
          </ul>
          <ul>
            <li>HubSpot</li>
            <li>Claude Code</li>
            <li>Canva</li>
            <li>Adobe Lightroom</li>
          </ul>
        </div>
      </div>
    </div>
    <div class="next next-dark"><span>Next:</span><a href="experience.html">Marketing experience <svg aria-hidden="true"><use href="#i-next"/></svg></a></div>
  </div>
</section>
EOF
page_foot; } > "$OUT/about.html"

# ======================= MY WORK (landing) =======================
{ page_head "My Work | Lily Brown" "Marketing experience, course projects and passion projects by Lily Brown." work "page-work"
cat <<'EOF'
<section class="work" aria-labelledby="work-title">
  <h1 class="brown-banner" id="work-title">My Work</h1>
  <div class="explore">
    <div class="wrap">
      <div class="explore-grid explore-grid-3">
        <article class="ecard">
          <div class="ecard-img"><img src="images/card-experience.jpg" alt="Laptop and iced matcha on a desk" style="object-position:50% 58%" loading="lazy"></div>
          <div class="ecard-body">
            <h2 class="h3-like">Marketing<br>Experience</h2>
            <p>See my internship and campus marketing roles.</p>
          </div>
          <a class="btn btn-pink btn-sm btn-framed ecard-btn" href="experience.html" aria-label="Explore Marketing Experience">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
        </article>
        <article class="ecard">
          <div class="ecard-img"><img src="images/card-course.jpg" alt="Wilson Hall at James Madison University" style="object-position:50% 83%" loading="lazy"></div>
          <div class="ecard-body">
            <h2 class="h3-like">Course<br>Projects</h2>
            <p>Explore campaigns, rebrands and business plans from class.</p>
          </div>
          <a class="btn btn-pink btn-sm btn-framed ecard-btn" href="course-projects.html" aria-label="Explore Course Projects">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
        </article>
        <article class="ecard">
          <div class="ecard-img"><img src="images/card-passion.jpg" alt="Collage materials spread across a table" style="object-position:50% 50%" loading="lazy"></div>
          <div class="ecard-body">
            <h2 class="h3-like">Passion<br>Projects</h2>
            <p>Browse the creative work I make for fun.</p>
          </div>
          <a class="btn btn-pink btn-sm btn-framed ecard-btn" href="passion-projects.html" aria-label="Explore Passion Projects">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
        </article>
      </div>
      <div class="next next-light"><span>Next:</span><a href="experience.html">Marketing experience <svg aria-hidden="true"><use href="#i-next"/></svg></a></div>
    </div>
  </div>
</section>
EOF
page_foot; } > "$OUT/work.html"

# ======================= MARKETING EXPERIENCE (landing) =======================
{ page_head "Marketing Experience | Lily Brown" "Lily Brown's marketing roles: KME.Digital social media intern, JMU Student Leadership and Involvement program assistant, and Alpha Kappa Psi marketing committee." work "page-experience" exp "work.html" "My Work"
cat <<'EOF'
<section class="experience" aria-labelledby="experience-title">
  <h1 class="pink-banner" id="experience-title">Marketing Experience</h1>
  <div class="wrap">
    <div class="exp-grid">
      <article class="xcard">
        <div class="xcard-img"><img src="images/exp-kme.jpg" alt="The KME.Digital team in branded shirts" style="object-position:87% 62%" loading="lazy"></div>
        <a class="btn btn-pink btn-framed xcard-btn" href="kme-digital.html" aria-label="Explore KME.Digital">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
        <div class="xcard-text">
          <p class="xcard-role">Social Media Intern</p>
          <h2 class="xcard-org">KME.Digital</h2>
        </div>
      </article>
      <article class="xcard">
        <div class="xcard-img"><img src="images/card-course.jpg" alt="Wilson Hall at James Madison University" style="object-position:50% 52%" loading="lazy"></div>
        <a class="btn btn-pink btn-framed xcard-btn" href="jmu-student-life.html" aria-label="Explore JMU Student Leadership and Involvement">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
        <div class="xcard-text">
          <p class="xcard-role">Program Assistant</p>
          <h2 class="xcard-org">JMU SLI</h2>
        </div>
      </article>
      <article class="xcard">
        <div class="xcard-img"><img src="images/exp-akpsi.jpg" alt="Alpha Kappa Psi members holding the chapter letters" style="object-position:50% 45%" loading="lazy"></div>
        <a class="btn btn-pink btn-framed xcard-btn" href="jmu-akpsi.html" aria-label="Explore JMU Alpha Kappa Psi">Explore <svg aria-hidden="true"><use href="#i-next"/></svg></a>
        <div class="xcard-text">
          <p class="xcard-role">Marketing Committee</p>
          <h2 class="xcard-org">JMU AKPsi</h2>
        </div>
      </article>
    </div>
    <div class="resume-row">
      <a class="btn btn-outline btn-lg" href="Lily-Brown-Resume.pdf" target="_blank" rel="noopener">View full resume <svg aria-hidden="true"><use href="#i-next"/></svg></a>
    </div>
    <div class="next next-pink"><span>Next:</span><a href="course-projects.html">Course projects <svg aria-hidden="true"><use href="#i-next"/></svg></a></div>
  </div>
</section>
EOF
page_foot; } > "$OUT/experience.html"

# ======================= KME.DIGITAL =======================
{ page_head "KME.Digital | Lily Brown" "Social media work Lily Brown created as a KME.Digital intern." work "page-role" kme "experience.html" "Marketing Experience"
cat <<'EOF'
<section class="role" aria-labelledby="role-title">
  <header class="role-head wrap">
    <h1 class="role-title halo" id="role-title">KME.Digital</h1>
    <p class="role-sub">Social Media Intern</p>
  </header>
  <section class="featured-results wrap" id="results" aria-labelledby="results-title">
    <h2 class="results-title" id="results-title">Featured Client Results</h2>
    <ul class="fr-grid">
      <li><b>390%+</b><span>engagement growth</span><small>Mental health practice, Oct vs. Sep 2026</small></li>
      <li><b>60%+</b><span>impression growth</span><small>Mental health practice, Oct vs. Sep 2026</small></li>
      <li><b>230%+</b><span>audience growth</span><small>B2B data company, Jun–Oct 2026 vs. prior 4 months</small></li>
      <li><b>11%+</b><span>LinkedIn engagement rate</span><small>B2B data company and mental health practice, 2026</small></li>
    </ul>
    <p class="results-source">From Sprout Social performance reports for KME.Digital client accounts.</p>
  </section>
  <h2 class="samples-title wrap">Work Samples</h2>
  <div class="carousel" data-carousel data-filter="industry" data-start="0" aria-roledescription="carousel" aria-label="KME.Digital work samples">
EOF
bash "$(dirname "$0")/slides.sh" kme
cat <<'EOF'
    <button class="car-btn car-prev" type="button" aria-label="Previous sample"><svg aria-hidden="true"><use href="#i-prev"/></svg></button>
    <button class="car-btn car-next" type="button" aria-label="Next sample"><svg aria-hidden="true"><use href="#i-next"/></svg></button>
  </div>
  <div class="car-caption" aria-live="polite"><p class="car-kicker"></p><p class="car-title"></p><p class="car-desc"></p><p class="car-goal" hidden></p><p class="car-tools"></p><p class="car-link" hidden><a href="#" target="_blank" rel="noopener"></a></p></div>
  <hr class="role-rule">
  <div class="role-body wrap">
    <p class="role-summary">I create social media content for <b>7–10 agency clients</b>, including <b>home services companies, health and wellness practices, a fashion resale app, B2B tech and community organizations</b>. I design graphics and edit <b>short-form video</b> using <b>Canva, CapCut and Adobe After Effects</b>, matching each client's <b>brand voice and guidelines</b>, and I <b>schedule and publish posts</b> across social media platforms while <b>monitoring engagement</b>.</p>
  </div>
  <div class="wrap page-nav"><div class="next next-pink next-back"><span>Back:</span><a href="experience.html"><svg aria-hidden="true"><use href="#i-prev"/></svg> Marketing experience</a></div><div class="next next-pink"><span>Next:</span><a href="jmu-student-life.html">JMU Student Life <svg aria-hidden="true"><use href="#i-next"/></svg></a></div></div>
</section>
EOF
page_foot lightbox; } > "$OUT/kme-digital.html"

# ======================= JMU STUDENT LIFE =======================
{ page_head "JMU Student Life | Lily Brown" "Print and social media Lily Brown designed as a JMU Student Leadership and Involvement program assistant." work "page-role" sli "experience.html" "Marketing Experience"
cat <<'EOF'
<section class="role" aria-labelledby="role-title">
  <header class="role-head wrap">
    <h1 class="role-title halo" id="role-title">JMU Student Life</h1>
    <p class="role-sub">Student Leadership and Involvement Program Assistant</p>
  </header>
  <div class="role-top role-top-single wrap">
    <p class="role-summary">I oversee <b>front desk operations</b>, providing quality customer service to <b>2,000+ students and professional staff</b>. I design <b>marketing assets</b>, including <b>social media posts, flyers and digital signage</b>, that promote campus resources to <b>20,000+ students</b>, and I help run <b>JMU Student Organization Night</b> for <b>350+ organizations</b> and <b>6,000+ attendees</b>.</p>
  </div>
  <h2 class="samples-title wrap">Work Samples</h2>
  <div class="carousel" data-carousel data-start="0" aria-roledescription="carousel" aria-label="JMU Student Life work samples">
EOF
bash "$(dirname "$0")/slides.sh" sli
cat <<'EOF'
    <button class="car-btn car-prev" type="button" aria-label="Previous sample"><svg aria-hidden="true"><use href="#i-prev"/></svg></button>
    <button class="car-btn car-next" type="button" aria-label="Next sample"><svg aria-hidden="true"><use href="#i-next"/></svg></button>
  </div>
  <div class="car-caption" aria-live="polite"><p class="car-kicker"></p><p class="car-title"></p><p class="car-desc"></p><p class="car-goal" hidden></p><p class="car-tools"></p><p class="car-link" hidden><a href="#" target="_blank" rel="noopener"></a></p></div>
  <div class="wrap page-nav"><div class="next next-pink next-back"><span>Back:</span><a href="experience.html"><svg aria-hidden="true"><use href="#i-prev"/></svg> Marketing experience</a></div><div class="next next-pink"><span>Next:</span><a href="jmu-akpsi.html">JMU AKPsi <svg aria-hidden="true"><use href="#i-next"/></svg></a></div></div>
</section>
EOF
page_foot lightbox; } > "$OUT/jmu-student-life.html"

# ======================= JMU AKPSI =======================
{ page_head "JMU Alpha Kappa Psi | Lily Brown" "How Lily Brown grew JMU Alpha Kappa Psi's Instagram views 327.9% in 90 days on the chapter's marketing committee." work "page-role" akpsi "experience.html" "Marketing Experience"
cat <<'EOF'
<section class="role akpsi" aria-labelledby="role-title">
  <header class="role-head wrap">
    <h1 class="role-title halo" id="role-title">JMU</h1>
    <p class="role-sub">Alpha Kappa Psi Marketing Committee</p>
  </header>

  <div class="wrap akpsi-results">
    <p class="results-period">Chapter Instagram, 90 days</p>
    <ul class="big-stats" aria-label="Instagram results">
      <li><b>176K+</b><span>views</span><em>325%+</em></li>
      <li><b>21K+</b><span>viewers</span><em>260%+</em></li>
    </ul>
  </div>

  <div class="wrap akpsi-grid">
    <figure class="akpsi-phone">
      <img src="images/work/akpsi-insights.jpg" alt="Instagram Insights dashboard for the chapter: 176,262 views and 21,706 viewers over 90 days" width="738" height="1600">
      <figcaption>Instagram Insights, 90-day view</figcaption>
    </figure>

    <div class="akpsi-side">
      <h2 class="akpsi-h">Where the views came from</h2>
      <ul class="bars" aria-label="Views by content type">
        <li><span class="bar-label">Posts</span><span class="bar"><i style="width:100%"></i></span><b>112K</b></li>
        <li><span class="bar-label">Stories</span><span class="bar"><i style="width:42.9%"></i></span><b>48K</b></li>
        <li><span class="bar-label">Reels</span><span class="bar"><i style="width:14.3%"></i></span><b>16K</b></li>
      </ul>
      <p class="akpsi-note">Feed posts carried most of the reach, which is where the chapter's event recaps and graphics live.</p>

      <h2 class="akpsi-h">Featured post</h2>
      <figure class="akpsi-post">
        <img src="images/work/akpsi-yellow-rose.jpg" alt="Yellow Rose Formal event recap cover, Fall 2026" width="1080" height="1350" loading="lazy">
        <figcaption>
          <span class="car-kicker">JMU AKPsi Instagram</span>
          <b>Event Recap Cover</b>
          <span>Social graphic cover recapping the chapter's Fall 2026 Yellow Rose Formal.</span>
          <span class="car-tools">Made with Canva</span>
        </figcaption>
      </figure>
    </div>
  </div>

  <hr class="role-rule">
  <div class="role-body wrap">
    <p class="role-summary">On the chapter's <b>Marketing and Event Planning Committees</b>, I support the creation of <b>social media assets</b>, like the <b>Yellow Rose Formal recap</b>, that helped grow the chapter Instagram to <b>176K+ views (+325%)</b> and <b>21K+ viewers (+260%)</b>. On the Event Planning Committee, I plan the chapter's <b>winter and spring away formals</b> for <b>120+ attendees</b>, and I help organize <b>business panels and fundraising events</b> that support the chapter's initiatives.</p>
  </div>
  <div class="wrap page-nav"><div class="next next-pink next-back"><span>Back:</span><a href="experience.html"><svg aria-hidden="true"><use href="#i-prev"/></svg> Marketing experience</a></div><div class="next next-pink"><span>Next:</span><a href="course-projects.html">Course projects <svg aria-hidden="true"><use href="#i-next"/></svg></a></div></div>
</section>
EOF
page_foot; } > "$OUT/jmu-akpsi.html"

# ======================= COURSE PROJECTS =======================
{ page_head "Course Projects | Lily Brown" "Design and marketing projects Lily Brown created for her JMU courses." work "page-gallery" course "work.html" "My Work"
cat <<'EOF'
<section class="gallery" aria-labelledby="gallery-title">
  <h1 class="brown-banner" id="gallery-title">Course Projects</h1>
  <div class="carousel" data-carousel data-start="0" aria-roledescription="carousel" aria-label="Course project samples">
EOF
bash "$(dirname "$0")/slides.sh" course
cat <<'EOF'
    <button class="car-btn car-prev" type="button" aria-label="Previous project"><svg aria-hidden="true"><use href="#i-prev"/></svg></button>
    <button class="car-btn car-next" type="button" aria-label="Next project"><svg aria-hidden="true"><use href="#i-next"/></svg></button>
  </div>
  <div class="car-caption" aria-live="polite"><p class="car-kicker"></p><p class="car-title"></p><p class="car-desc"></p><p class="car-goal" hidden></p><p class="car-tools"></p><p class="car-link" hidden><a href="#" target="_blank" rel="noopener"></a></p></div>
  <div class="wrap"><div class="next next-pink"><span>Next:</span><a href="passion-projects.html">Passion projects <svg aria-hidden="true"><use href="#i-next"/></svg></a></div></div>
</section>
EOF
page_foot lightbox; } > "$OUT/course-projects.html"

# ======================= PASSION PROJECTS =======================
{ page_head "Passion Projects | Lily Brown" "Personal design projects by Lily Brown: posters, collages, planners and a sticker shop." work "page-gallery" passion "work.html" "My Work"
cat <<'EOF'
<section class="gallery" aria-labelledby="gallery-title">
  <h1 class="brown-banner" id="gallery-title">Passion Projects</h1>
  <div class="carousel" data-carousel data-start="0" aria-roledescription="carousel" aria-label="Passion project samples">
EOF
bash "$(dirname "$0")/slides.sh" passion
cat <<'EOF'
    <button class="car-btn car-prev" type="button" aria-label="Previous project"><svg aria-hidden="true"><use href="#i-prev"/></svg></button>
    <button class="car-btn car-next" type="button" aria-label="Next project"><svg aria-hidden="true"><use href="#i-next"/></svg></button>
  </div>
  <div class="car-caption" aria-live="polite"><p class="car-kicker"></p><p class="car-title"></p><p class="car-desc"></p><p class="car-goal" hidden></p><p class="car-tools"></p><p class="car-link" hidden><a href="#" target="_blank" rel="noopener"></a></p></div>
  <div class="wrap"><div class="next next-pink"><span>Next:</span><a href="contact.html">Contact <svg aria-hidden="true"><use href="#i-next"/></svg></a></div></div>
</section>
EOF
page_foot lightbox; } > "$OUT/passion-projects.html"

# ======================= MERCY HOUSE CASE STUDY =======================
{ page_head "Mercy House Case Study | Lily Brown" "How Lily Brown and Lauren Bailey gave Mercy House, a Harrisonburg family shelter and thrift nonprofit, a modern brand refresh and planned its donation drive campaign." work "page-case" mercy "course-projects.html" "Course Projects"
cat <<'EOF'
<article class="case">
  <header class="case-hero">
    <div class="wrap">
      <p class="case-kicker">Case Study · Course Project</p>
      <h1 class="case-title"><span class="script halo">Mercy</span> <span class="case-title-word">House</span></h1>
      <p class="case-sub">A modern brand refresh and donation drive campaign</p>
      <dl class="case-meta">
        <div><dt>Client</dt><dd>Mercy House, a family shelter and thrift nonprofit in Harrisonburg, VA</dd></div>
        <div><dt>Course</dt><dd>Digital Vector Design (MKTG 331), Spring 2026</dd></div>
        <div><dt>Team</dt><dd>Lily Brown and Lauren Bailey</dd></div>
        <div><dt>My role</dt><dd>Shared every stage with Lauren: research, the logo and identity system, the brand guide, and the campaign and activation plan</dd></div>
        <div><dt>Tools</dt><dd>Adobe Illustrator, Photoshop and Canva, plus ChatGPT for early exploration</dd></div>
        <div><dt>Goal</dt><dd>25% more in-person clothing and furniture donations over an 8-week drive</dd></div>
      </dl>
      <div class="btn-row">
        <a class="btn btn-pink" href="files/Mercy-House-Rebrand-Campaign.pdf" target="_blank" rel="noopener">Full campaign book (PDF) <svg aria-hidden="true"><use href="#i-next"/></svg></a>
        <a class="btn btn-outline btn-on-dark" href="#book">See the work <svg aria-hidden="true"><use href="#i-next"/></svg></a>
      </div>
    </div>
  </header>

  <section class="case-section wrap" aria-labelledby="c1">
    <p class="case-step">01</p>
    <div class="case-body">
      <h2 id="c1">The challenge</h2>
      <p>Mercy House runs a family shelter, rapid rehousing and thrift stores, and its website reports real reach. Its brand didn't carry that weight. It had a website and a Facebook page, an inactive Instagram, one font for everything, and thrift stores that looked like a separate organization from the shelter they fund. It needed a modern refresh that tied the whole organization together.</p>
      <ul class="stat-tiles">
        <li><b>309</b><span>individuals served</span></li>
        <li><b>145</b><span>households served</span></li>
        <li><b>2</b><span>active channels: website and Facebook</span></li>
      </ul>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="c2">
    <p class="case-step">02</p>
    <div class="case-body">
      <h2 id="c2">Research</h2>
      <p>We compared Mercy House with two peers, Habitat ReStore and Open Doors, on visual identity, consistency, audience engagement and emotional appeal, then ran a SWOT analysis.</p>
      <div class="case-cols">
        <div>
          <h3>What we found</h3>
          <ul>
            <li>Mercy House had the strongest mission and the most authentic, community-first voice.</li>
            <li>Peers won on consistency: one look and one message across every channel.</li>
            <li>Its audience skewed toward existing local supporters, with little reach to younger donors.</li>
          </ul>
        </div>
        <div>
          <h3>The opportunity</h3>
          <ul>
            <li>Show how every thrift purchase directly helps local families.</li>
            <li>Build a cohesive identity that works on the website and on social.</li>
            <li>Reach younger donors and volunteers on Instagram.</li>
          </ul>
        </div>
      </div>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="c3">
    <p class="case-step">03</p>
    <div class="case-body">
      <h2 id="c3">Strategy</h2>
      <ol class="case-list">
        <li><b>Build a social presence.</b> A social media brand guide and new accounts on the platforms Mercy House wasn't using.</li>
        <li><b>Create a typography system.</b> Clear rules for headers, subheads and body so every channel looks related.</li>
        <li><b>Connect the missions.</b> Promote the shelter and the thrift stores evenly, under one consistent brand.</li>
      </ol>
      <blockquote class="case-quote">
        <p>For local families experiencing housing instability and community members looking to make an impact, Mercy House is the nonprofit that provides immediate support and a path to long-term stability.</p>
        <footer>Positioning statement</footer>
      </blockquote>
      <ul class="chips" aria-label="Brand traits">
        <li>Community-driven</li><li>Compassionate</li><li>Trustworthy</li><li>Welcoming</li>
      </ul>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="c4">
    <p class="case-step">04</p>
    <div class="case-body">
      <h2 id="c4">Identity</h2>
      <p>The new mark pairs a house outline, for shelter and stability, with a path leading in, for welcome. It was drawn in Illustrator with the pen tool and shape builder. After critique we simplified the mark, tightened spacing and raised color contrast so it holds up small.</p>
      <figure class="case-figure">
        <img src="images/work/mercy/logo-system.jpg" alt="Mercy House logo system: full-color logo, MH submark, black and white, and reversed versions" width="1800" height="428" loading="lazy">
      </figure>
      <ul class="swatches" aria-label="Color palette">
        <li><i style="background:#1c75bb"></i><b>Primary</b><span>#1C75BB</span></li>
        <li><i style="background:#0a6b37"></i><b>Secondary</b><span>#0A6B37</span></li>
        <li><i style="background:#a87c4f"></i><b>Accent</b><span>#A87C4F</span></li>
        <li><i style="background:#371d02"></i><b>Neutral</b><span>#371D02</span></li>
        <li><i style="background:#faf4e6"></i><b>Neutral</b><span>#FAF4E6</span></li>
      </ul>
      <p class="case-note"><b>Type:</b> Avenir Bold for headers (35 pt) and subheads (25 pt), Avenir Roman for body copy (17 pt).</p>
      <p class="case-note"><b>On AI:</b> We prompted ChatGPT for early logo concepts. They looked polished but generic, with no tie to Mercy House's mission or audience, so the final decisions came from our research instead.</p>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="c5">
    <p class="case-step">05</p>
    <div class="case-body">
      <h2 id="c5">The campaign</h2>
      <p>An 8-week annual donation drive built around one message: <b>"Supporting families strengthens communities."</b> The goal was a 25% increase in in-person clothing and furniture donations from the Harrisonburg community.</p>
      <div class="persona">
        <img src="images/work/mercy/persona.jpg" alt="Persona card for Maya Smith, age 21, Harrisonburg, VA" width="1800" height="835" loading="lazy">
        <div>
          <h3>Who we designed for: Maya, 21</h3>
          <p>A JMU student who wants to see real local impact. She's busy, skims long messages, and acts when the next step is obvious. She lives on Instagram and email.</p>
        </div>
      </div>
      <ol class="funnel">
        <li><b>Awareness</b><span>Instagram and Facebook carousel introducing the drive and the items needed</span></li>
        <li><b>Consideration</b><span>Landing page that answers what to donate, where, and how it helps</span></li>
        <li><b>Conversion</b><span>Email reminder with drop-off details and one "Donate Today" button</span></li>
      </ol>
      <p>We planned tests along the way: a banner ad pitting "Give Stability Today" against the more urgent "Families Need Support Now", two email subject lines, and a retargeting ad for people who visited the donation page without giving.</p>
      <h3>KPI targets</h3>
      <div class="table-scroll">
        <table class="kpi">
          <thead><tr><th scope="col">Channel</th><th scope="col">Metric</th><th scope="col">Target</th></tr></thead>
          <tbody>
            <tr><td>Social</td><td>Engagement rate</td><td>0.2–1%+</td></tr>
            <tr><td>Social</td><td>Click-through rate</td><td>1–2%</td></tr>
            <tr><td>Landing page</td><td>Conversion rate</td><td>8–10%</td></tr>
            <tr><td>Landing page</td><td>Bounce rate</td><td>Under 50%</td></tr>
            <tr><td>Email</td><td>Open rate</td><td>30–40%</td></tr>
            <tr><td>Email</td><td>Click rate</td><td>3–4%</td></tr>
            <tr><td>Paid ads</td><td>Click-through rate</td><td>4–5%</td></tr>
            <tr><td>Paid ads</td><td>Cost per click</td><td>$1.50–$2.50</td></tr>
          </tbody>
        </table>
      </div>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="c6">
    <p class="case-step">06</p>
    <div class="case-body">
      <h2 id="c6">Community activation</h2>
      <p>"Stability Starts Here" takes the campaign offline: a pop-up donation drive with JMU student organizations and local businesses, where people drop off items, scan a QR code to volunteer, and learn where their donation goes. We planned it in an ADA-accessible spot near campus and transit, with materials in English and Spanish.</p>
      <h3>Campaign goals</h3>
      <ul class="stat-tiles">
        <li><b>45</b><span>new volunteers</span></li>
        <li><b>150</b><span>donated items</span></li>
        <li><b>125</b><span>new email subscribers</span></li>
        <li><b>3</b><span>local partnerships</span></li>
      </ul>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="c7">
    <p class="case-step">07</p>
    <div class="case-body">
      <h2 id="c7">What I learned</h2>
      <ol class="case-list">
        <li><b>Consistency is what makes a brand recognizable.</b> Mercy House's problem wasn't a lack of good work. Its platforms just didn't look or sound related. One system for logo, color and type did more than any single new design.</li>
        <li><b>Critique makes the work better.</b> Simplifying the logo, tightening spacing and raising contrast after feedback made it cleaner, more scalable and closer to the brand's message.</li>
        <li><b>AI is a starting point, not the strategy.</b> ChatGPT's logo concepts looked polished but generic. The choices that worked came from understanding the audience and the mission.</li>
      </ol>
    </div>
  </section>
</article>

<section class="gallery case-book" id="book" aria-labelledby="book-title">
  <h2 class="brown-banner" id="book-title">From the Campaign Book</h2>
  <div class="carousel" data-carousel data-start="0" aria-roledescription="carousel" aria-label="Mercy House campaign book highlights">
EOF
bash "$(dirname "$0")/slides.sh" mercy
cat <<'EOF'
    <button class="car-btn car-prev" type="button" aria-label="Previous piece"><svg aria-hidden="true"><use href="#i-prev"/></svg></button>
    <button class="car-btn car-next" type="button" aria-label="Next piece"><svg aria-hidden="true"><use href="#i-next"/></svg></button>
  </div>
  <div class="car-caption" aria-live="polite"><p class="car-kicker"></p><p class="car-title"></p><p class="car-desc"></p><p class="car-goal" hidden></p><p class="car-tools"></p><p class="car-link" hidden><a href="#" target="_blank" rel="noopener"></a></p></div>
  <div class="wrap"><div class="next next-pink"><span>Next:</span><a href="passion-projects.html">Passion projects <svg aria-hidden="true"><use href="#i-next"/></svg></a></div></div>
</section>
EOF
page_foot lightbox; } > "$OUT/case-mercy-house.html"

# ======================= SHENANDOAH CASE STUDY =======================
{ page_head "Shenandoah Caverns Case Study | Lily Brown" "A year-long, \$50,000 integrated marketing campaign plan for Shenandoah Caverns, built by a six-person team with Lily Brown as Media Planner." work "page-case" shen "course-projects.html" "Course Projects"
cat <<'EOF'
<article class="case">
  <header class="case-hero">
    <div class="wrap">
      <p class="case-kicker">Case Study · Course Project</p>
      <h1 class="case-title"><span class="script halo">Shenandoah</span> <span class="case-title-word">Caverns</span></h1>
      <p class="case-sub">Integrated marketing communications campaign plan</p>
      <dl class="case-meta">
        <div><dt>Client</dt><dd>Shenandoah Caverns and American Celebration on Parade, Quicksburg, VA</dd></div>
        <div><dt>Course</dt><dd>Integrated Marketing Communications (MKTG 384), Spring 2026</dd></div>
        <div><dt>My role</dt><dd>Media Planner on a six-person agency team, Lighthouse Solutions</dd></div>
        <div><dt>Campaign</dt><dd>"A World Below, with an Experience from Above," January–December 2027</dd></div>
        <div><dt>Goal</dt><dd>Grow ticket sales 20% by December 31, 2027</dd></div>
      </dl>
      <div class="btn-row">
        <a class="btn btn-outline btn-on-dark" href="#book">See the campaign <svg aria-hidden="true"><use href="#i-next"/></svg></a>
      </div>
    </div>
  </header>

  <div class="wrap case-stats">
    <ul class="stat-tiles" aria-label="Campaign at a glance">
      <li><b>$50K</b><span>campaign budget</span></li>
      <li><b>20%</b><span>ticket sales growth goal</span></li>
      <li><b>40%</b><span>lift targeted in awareness, interest and desire</span></li>
      <li><b>5</b><span>integrated channels</span></li>
    </ul>
  </div>

  <section class="case-section wrap" aria-labelledby="s1">
    <p class="case-step">01</p>
    <div class="case-body">
      <h2 id="s1">The challenge</h2>
      <p>Shenandoah Caverns has distinctive attractions but <b>limited awareness and weak differentiation</b>. Many travelers assume every cave is the same, and its closest rival, <b>Luray Caverns</b>, is the largest cavern system in the eastern U.S. with more than 500,000 visitors a year. The opportunity: the growing number of travelers looking for <b>regional, educational, drive-to experiences</b>.</p>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="s2">
    <p class="case-step">02</p>
    <div class="case-body">
      <h2 id="s2">Research and audience insight</h2>
      <p>We reviewed one direct and four indirect competitors (Luray Caverns, Skyline Caverns, Massanutten Resort, Bryce Resort and Shenandoah National Park), mined Google, TripAdvisor and Yelp reviews, and ran a SWOT analysis.</p>
      <div class="case-cols">
        <div>
          <h3>What we found</h3>
          <ul>
            <li>Visitors praised the formations, the family-friendly feel and the accessibility, but some felt the tour was short for the price.</li>
            <li>Its real differentiators were underused: the only caverns with an elevator, multiple attractions in one visit, women-owned, and right off I-81.</li>
            <li>Social presence was thin, though seasonal posts and short-form video drew the most engagement.</li>
          </ul>
        </div>
        <div>
          <h3>Who we targeted</h3>
          <ul>
            <li><b>Primary: Urban Family Nature Escapists.</b> Parents 25–45 with kids 6–17, within a 2–3 hour drive.</li>
            <li><b>Secondary: Educated, Nature-Oriented Adults.</b> Ages 30–60, within a 3–4 hour drive, seeking authentic getaways.</li>
          </ul>
        </div>
      </div>
      <blockquote class="case-quote">
        <p>I'm looking for something to break up my weekend and make memories with my family away from the city.</p>
        <footer>"Busy Bridget," 42, Fairfax, VA: our primary persona</footer>
      </blockquote>
      <p class="case-note"><b>The insight:</b> parents like Bridget want screen-free, educational time together within a short drive, but feel overwhelmed choosing between look-alike attractions. Standing out meant selling the whole day, not just a cave tour.</p>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="s3">
    <p class="case-step">03</p>
    <div class="case-body">
      <h2 id="s3">Strategy</h2>
      <blockquote class="case-quote">
        <p>For urban nature escapists with children and educated adults seeking authentic, regional experiences, Shenandoah Caverns is the destination that delivers meaningful underground exploration and education, combining guided tours, elevator accessibility and American Celebration on Parade into one inclusive, multi-attraction visit.</p>
        <footer>Positioning statement</footer>
      </blockquote>
      <p>Our theme, <b>"A World Below, with an Experience from Above,"</b> leads with the caverns, the brand's biggest draw, while pulling in the parade floats and events that set it apart from competitors. It gives every channel one consistent line to build from.</p>
      <ul class="chips" aria-label="Differentiators">
        <li>Elevator accessible</li><li>Multiple attractions, one visit</li><li>Educational</li><li>Women-owned</li><li>Off I-81</li>
      </ul>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="s4">
    <p class="case-step">04</p>
    <div class="case-body">
      <h2 id="s4">Objectives and KPIs</h2>
      <p>The business goal is <b>20% more ticket sales</b>. We broke it into communication objectives for each stage of the customer journey, each with the metrics that would prove it.</p>
      <div class="table-scroll">
        <table class="kpi kpi-stages">
          <thead><tr><th scope="col">Stage</th><th scope="col">Target</th><th scope="col">How we'd measure it</th></tr></thead>
          <tbody>
            <tr><td>Awareness</td><td>+40%</td><td>Reach, impressions, video views, brand recall</td></tr>
            <tr><td>Interest</td><td>+40%</td><td>Engagement rate, shares, event page visits</td></tr>
            <tr><td>Desire</td><td>+40%</td><td>Website visits, return visitors, intent to visit, saves</td></tr>
            <tr><td>Action</td><td>+20%</td><td>Ticket sales, attendance, email click-through</td></tr>
            <tr><td>Repeat visits</td><td>+15–20%</td><td>Repeat purchases, loyalty participation, post-visit engagement</td></tr>
          </tbody>
        </table>
      </div>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="s5">
    <p class="case-step">05</p>
    <div class="case-body">
      <h2 id="s5">The media plan: my role</h2>
      <p>As Media Planner, I helped map each channel to a stage of the customer journey and split the <b>$50,000 budget</b> across five channels.</p>
      <ul class="channel-list" aria-label="What each channel does">
        <li><b>Digital &amp; search</b><span>SEO, geo-targeted display, travel-site placements and retargeting to reach families while they plan trips</span></li>
        <li><b>Social media</b><span>Paid Instagram and Facebook, influencer visits and seasonal stories to build desire and bring visitors back</span></li>
        <li><b>Events &amp; promo</b><span>A mobile gemstone-sluice pop-up, the Parade After Dark event and collectible rewards to drive visits now</span></li>
        <li><b>PR &amp; sponsorships</b><span>A "Hidden Gem of Virginia" earned media push, hosted media visits and STEM library partnerships for credibility</span></li>
        <li><b>Print &amp; out-of-home</b><span>I-81 billboards and direct mail to catch drive-through travelers</span></li>
      </ul>
      <ul class="bars case-bars" aria-label="Budget by channel">
        <li><span class="bar-label">Events &amp; promotion</span><span class="bar"><i style="width:100%"></i></span><b>$12.5K</b></li>
        <li><span class="bar-label">Digital marketing</span><span class="bar"><i style="width:80%"></i></span><b>$10K</b></li>
        <li><span class="bar-label">Social media</span><span class="bar"><i style="width:80%"></i></span><b>$10K</b></li>
        <li><span class="bar-label">Print &amp; out-of-home</span><span class="bar"><i style="width:80%"></i></span><b>$10K</b></li>
        <li><span class="bar-label">Public relations</span><span class="bar"><i style="width:60%"></i></span><b>$7.5K</b></li>
      </ul>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="s6">
    <p class="case-step">06</p>
    <div class="case-body">
      <h2 id="s6">The creative</h2>
      <p>We rebuilt the brand with a <b>new brand board</b>, then designed campaign pieces including an <b>event newsletter</b>, an <b>After Dark event wristband</b>, social posts, billboards and direct mail.</p>
      <div class="case-trio">
        <img src="images/work/shenandoah-brand-board.jpg" alt="Shenandoah Caverns brand board" loading="lazy">
        <img src="images/work/shenandoah-newsletter.jpg" alt="Shenandoah Caverns November event newsletter" loading="lazy">
        <img src="images/work/shenandoah-after-dark-ticket.jpg" alt="After Dark event wristband" loading="lazy">
      </div>
    </div>
  </section>

  <section class="case-section wrap" aria-labelledby="s7">
    <p class="case-step">07</p>
    <div class="case-body">
      <h2 id="s7">Measuring success</h2>
      <p>Every channel ties back to <b>ticket sales, attendance and revenue</b>. We planned to track results with QR and referral codes on print and event pieces, on-site ticket counts, website and search analytics, retargeting and email metrics, and review and user-generated content monitoring.</p>
    </div>
  </section>
</article>

<section class="gallery case-book" id="book" aria-labelledby="book-title">
  <h2 class="brown-banner" id="book-title">From the Campaign Deck</h2>
  <div class="carousel" data-carousel data-start="0" aria-roledescription="carousel" aria-label="Shenandoah Caverns campaign deck">
EOF
bash "$(dirname "$0")/slides.sh" shen
cat <<'EOF'
    <button class="car-btn car-prev" type="button" aria-label="Previous slide"><svg aria-hidden="true"><use href="#i-prev"/></svg></button>
    <button class="car-btn car-next" type="button" aria-label="Next slide"><svg aria-hidden="true"><use href="#i-next"/></svg></button>
  </div>
  <div class="car-caption" aria-live="polite"><p class="car-kicker"></p><p class="car-title"></p><p class="car-desc"></p><p class="car-goal" hidden></p><p class="car-tools"></p><p class="car-link" hidden><a href="#" target="_blank" rel="noopener"></a></p></div>
  <div class="wrap"><div class="next next-pink"><span>Next:</span><a href="passion-projects.html">Passion projects <svg aria-hidden="true"><use href="#i-next"/></svg></a></div></div>
</section>
EOF
page_foot lightbox; } > "$OUT/case-shenandoah.html"

# ======================= CONTACT =======================
{ page_head "Contact | Lily Brown" "Get in touch with Lily Brown about marketing and social media opportunities." contact "page-contact"
cat <<'EOF'
<section class="contact lace" aria-labelledby="contact-title">
  <div class="wrap">
    <header class="contact-head">
      <h1 class="contact-title" id="contact-title"><span class="script halo">Let's</span> <span class="contact-word">Connect</span></h1>
    </header>

    <ul class="contact-cards" aria-label="Contact options">
      <li class="ccard ccard-email">
        <a class="ccard-main" href="mailto:lilygiselle05@gmail.com">
          <svg class="ccard-icon" aria-hidden="true"><use href="#i-mail"/></svg>
          <span class="ccard-label">Email me</span>
          <span class="ccard-value">lilygiselle05@gmail.com</span>
        </a>
        <!-- Copies the address from the Email link above -->
        <button class="ccard-copy copy-email" type="button" aria-live="polite">Copy email</button>
      </li>
      <li class="ccard">
                <a class="ccard-main" href="https://linkedin.com/in/lily-brown-34a058336" target="_blank" rel="noopener">
          <svg class="ccard-icon" aria-hidden="true"><use href="#i-linkedin"/></svg>
          <span class="ccard-label">LinkedIn</span>
          <span class="ccard-value">Connect with me</span>
        </a>
      </li>
      <li class="ccard">
        <a class="ccard-main" href="Lily-Brown-Resume.pdf" target="_blank" rel="noopener">
          <svg class="ccard-icon" aria-hidden="true"><use href="#i-doc"/></svg>
          <span class="ccard-label">Resume</span>
          <span class="ccard-value">View my resume (PDF)</span>
        </a>
      </li>
    </ul>

    <article class="postcard" aria-labelledby="postcard-title">
      <h2 class="pc-title" id="postcard-title">Post Card</h2>
      <img class="pc-stamp" src="images/stamp.png" alt="" width="240" height="243">
      <div class="pc-message">
        <p>Thanks for stopping by!<br>
        I hope you enjoyed getting to know me a little better through my work. I've put a lot of time, creativity, and care into the projects you've seen here, and I'm excited to see where my passion for marketing takes me next.</p>
        <p>I'm always open to new opportunities, fresh ideas, and meeting people who share my love for all things creative. If you think we'd work well together, I'd love to hear from you!</p>
      </div>
      <div class="pc-sign">
        <p class="pc-line pc-line-1">Let's keep in touch!</p>
        <p class="pc-line pc-line-2">With love,</p>
        <p class="pc-line pc-line-3">Lily Brown</p>
        <p class="pc-line pc-line-4"><a href="mailto:lilygiselle05@gmail.com">lilygiselle05@gmail.com</a></p>
      </div>
    </article>

    <div class="next next-dark"><a href="index.html">Back to home <svg aria-hidden="true"><use href="#i-next"/></svg></a></div>
  </div>
</section>
EOF
page_foot; } > "$OUT/contact.html"

echo "Built: $(ls "$OUT"/*.html | xargs -n1 basename | tr '\n' ' ')"
