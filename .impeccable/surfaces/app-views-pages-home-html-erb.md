---
version: 2
slug: "app-views-pages-home-html-erb"
primary_target: "app/views/pages/home.html.erb"
related_targets: ["app/views/chats/show.html.erb", "app/views/chats/index.html.erb", "app/views/plans/show.html.erb", "app/views/sessions/new.html.erb", "app/views/registrations/new.html.erb"]
---

# Surface brief: StudyFit home + app

Scope: landing page (`/`, Experience/Persuade showcase) and the app screens (interview, My plans, plan, auth; Operate, inheriting the world).
Audience: visitors to a portfolio piece (recruiters, peers) who should feel the craft, and, in the story, university students before exams. Action: start the interview. Proof: the mechanism itself, played out in particles with labelled example data (no testimonials or numbers exist).
Constraints: keep concept, copy intent and every feature; one obvious action per screen; Rails + importmap, no build step; WCAG AA text, reduced-motion static fallback, no strobing.

## Direction contract

THESIS: Your answers become your week. One live WebGL particle field carries the whole story: a swirling cloud of answers, ten clusters for ten questions, a ring that reads you back, then the particles fill the real blocks of a weekly timetable. Refuses the static SaaS hero, the bento grid and three equal step cards.
OWN-WORLD: Deep violet space (#05040C to #1A1240), particles in violet #7B6CFF, cyan #38E8FF and magenta #FF4FD8 with white highlights. Bricolage Grotesque, huge and tight, for display; Geist for reading; Geist Mono only for times, counts and data labels. Pills for controls, a ring cursor, magnetic actions, word-by-word reveals.
STORY: The visitor sees a living system, understands in three pinned steps that StudyFit interviews you, checks what it heard and turns it into a timetable, trusts that the methods are research-backed, and starts the interview.
FIRST VIEWPORT: Full-bleed particle galaxy turning on the right, giant headline "Your answers become your week." bottom-left, one line of lead, a light pill "Start my interview" with "10 questions · about 5 minutes", a scroll cue.
FORM: Immersive WebGL Scene (safer re-roll, grounded); seed: seed:101c780dfd3d4be7. Raises: particles target real DOM rectangles so the timetable the visitor reads is the shape the field becomes; the interview's ambient field brightens while the coach writes.
FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict and a rewritten DESIGN.md.
