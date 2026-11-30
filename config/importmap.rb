# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "gsap" # @3.13.0 (UMD build, sets window.gsap)
pin "gsap-scrolltrigger" # @3.13.0 (UMD build, sets window.ScrollTrigger)
pin "lenis" # @1.3.4
pin_all_from "app/javascript/lib", under: "lib"
