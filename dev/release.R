# Release to CRAN -----------------------------------------------------------------
#
# Before you start:
# * the real maintainer email is in DESCRIPTION; CRAN sends a confirmation
#   link and check results there;
# * the package is on GitHub, GitHub Actions are green, and the pkgdown site is
#   online (CRAN checks the URLs in DESCRIPTION and README).
#
# devtools::release() walks through similar steps interactively.

# 1. Is the name still free on CRAN? ---------------------------------------------
install.packages(c("available", "rhub", "urlchecker", "spelling"))
available::available("tidynodes", browse = FALSE)

# 2. Release version --------------------------------------------------------------
usethis::use_version("minor")        # 0.0.0.9000 -> 0.1.0, updates NEWS.md heading

# 3. Checks -----------------------------------------------------------------------
devtools::document()
devtools::check(remote = TRUE, manual = TRUE)   # manual = TRUE needs LaTeX
urlchecker::url_check()
spelling::spell_check_package()

devtools::check_win_devel()          # Windows, R-devel; results by email (~30 min)
devtools::check_mac_release()        # macOS; results by email

rhub::rhub_setup()                   # once; adds a GitHub Actions workflow
rhub::rhub_check()                   # more platforms, runs on GitHub

# 4. Update cran-comments.md with the results -------------------------------------

# 5. Submit -----------------------------------------------------------------------
devtools::submit_cran()
# Then click the confirmation link in the email CRAN sends to the maintainer.

# 6. After acceptance -------------------------------------------------------------
usethis::use_github_release()        # tag and GitHub release
usethis::use_dev_version()           # back to 0.1.0.9000
