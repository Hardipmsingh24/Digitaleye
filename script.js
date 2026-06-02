const menuButton = document.querySelector(".menu-button");
const navLinks = document.querySelector(".nav__links");

if (menuButton && navLinks) {
  menuButton.addEventListener("click", () => {
    const isOpen = navLinks.classList.toggle("is-open");
    document.body.classList.toggle("menu-open", isOpen);
    menuButton.setAttribute("aria-expanded", String(isOpen));
  });
}

const year = document.querySelector("[data-year]");
if (year) {
  year.textContent = new Date().getFullYear();
}

const revealSections = document.querySelectorAll(".reveal-on-scroll");
if (revealSections.length) {
  if ("IntersectionObserver" in window) {
    const revealObserver = new IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          entry.target.classList.add("is-visible");
          revealObserver.unobserve(entry.target);
        }
      });
    }, { threshold: 0.18 });

    revealSections.forEach((section) => revealObserver.observe(section));
  } else {
    revealSections.forEach((section) => section.classList.add("is-visible"));
  }
}

const contactForm = document.querySelector("[data-contact-form]");
if (contactForm) {
  contactForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const data = new FormData(contactForm);
    const note = contactForm.querySelector(".form-note");
    const submitButton = contactForm.querySelector("button[type='submit']");

    if (note) {
      note.textContent = "Submitting your enquiry...";
    }

    if (submitButton) {
      submitButton.disabled = true;
    }

    try {
      const response = await fetch(contactForm.action, {
        method: "POST",
        body: data,
        headers: { Accept: "application/json" }
      });
      const result = await response.json();

      if (!response.ok || !result.ok) {
        throw new Error(result.message || "Unable to submit enquiry.");
      }

      contactForm.reset();
      if (note) {
        note.textContent = "Thank you. Your enquiry has been saved and emailed to our team.";
      }
    } catch (error) {
      if (note) {
        note.textContent = "Sorry, the form could not submit. Please call 07407 400744 or email info@digitaleyeuk.com.";
      }
    } finally {
      if (submitButton) {
        submitButton.disabled = false;
      }
    }
  });
}

const canvas = document.querySelector("#securityCanvas");
if (canvas) {
  const ctx = canvas.getContext("2d");
  const particles = [];
  const particleCount = 72;
  let width = 0;
  let height = 0;

  function resizeCanvas() {
    const rect = canvas.getBoundingClientRect();
    const ratio = window.devicePixelRatio || 1;
    width = Math.max(1, rect.width);
    height = Math.max(1, rect.height);
    canvas.width = width * ratio;
    canvas.height = height * ratio;
    ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
  }

  function seedParticles() {
    particles.length = 0;
    for (let i = 0; i < particleCount; i += 1) {
      particles.push({
        x: Math.random() * width,
        y: Math.random() * height,
        z: Math.random() * 1 + .35,
        vx: (Math.random() - .5) * .28,
        vy: (Math.random() - .5) * .28
      });
    }
  }

  function draw() {
    ctx.clearRect(0, 0, width, height);
    const cx = width * .52;
    const cy = height * .5;

    ctx.strokeStyle = "rgba(255,255,255,.08)";
    ctx.lineWidth = 1;
    for (let x = -width; x < width * 2; x += 34) {
      ctx.beginPath();
      ctx.moveTo(x, height);
      ctx.lineTo(cx + (x - cx) * .28, cy);
      ctx.stroke();
    }
    for (let y = 40; y < height; y += 34) {
      ctx.beginPath();
      ctx.moveTo(0, y);
      ctx.quadraticCurveTo(cx, cy - 70, width, y + 70);
      ctx.stroke();
    }

    particles.forEach((p, index) => {
      p.x += p.vx * p.z;
      p.y += p.vy * p.z;
      if (p.x < -20 || p.x > width + 20) p.vx *= -1;
      if (p.y < -20 || p.y > height + 20) p.vy *= -1;

      ctx.fillStyle = index % 5 === 0 ? "rgba(16,166,166,.85)" : "rgba(255,255,255,.48)";
      ctx.beginPath();
      ctx.arc(p.x, p.y, 1.8 * p.z, 0, Math.PI * 2);
      ctx.fill();

      for (let j = index + 1; j < particles.length; j += 1) {
        const q = particles[j];
        const dx = p.x - q.x;
        const dy = p.y - q.y;
        const dist = Math.hypot(dx, dy);
        if (dist < 92) {
          ctx.strokeStyle = `rgba(169,86,189,${(1 - dist / 92) * .28})`;
          ctx.beginPath();
          ctx.moveTo(p.x, p.y);
          ctx.lineTo(q.x, q.y);
          ctx.stroke();
        }
      }
    });

    requestAnimationFrame(draw);
  }

  resizeCanvas();
  seedParticles();
  draw();
  window.addEventListener("resize", () => {
    resizeCanvas();
    seedParticles();
  });
}
