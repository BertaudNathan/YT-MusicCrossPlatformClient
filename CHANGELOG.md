# Journal des modifications

Toutes les versions publiées, générées depuis les messages de commit
([Conventional Commits](https://www.conventionalcommits.org/fr/)).

## 0.6.0 — 2026-12-29

### Nouveautés

- **app** : Keep the listening history on the device (US-STATS-02)
- **app** : Ask before keeping a listening history (US-PRIVACY-01, US-PRIVACY-02)
- **app** : Show the listening statistics of the year (US-STATS-03)
- **app** : Open the statistics from the settings only
- **app** : Show the statistics of the previous years (US-STATS-06)
- **app** : Add the yearly retrospective (US-STATS-04)
- **app** : Bring the retrospective to life with photos, colours and motion

### Corrections

- **app** : Play the last track again once the queue has ended
- **app** : Delete the listening history without recording again
- **app** : Let the retrospective cards follow the finger
- **app** : Search the device first, and never lose a tap after a swipe

### Documentation

- Record the listening history on the device (US-STATS-02, ADR 0034)
- Say what a sign-out can lose of the current listen (ADR 0034)
- Record the consent to the listening history (ADR 0035)
- Describe the statistics of the year (US-STATS-03, REC-STATS-004)
- Describe the statistics of the previous years (US-STATS-06, REC-STATS-007)
- Describe the yearly retrospective (US-STATS-04, REC-STATS-006)
- Describe the images and motion of the retrospective (ADR 0036)
- Take US-STATS-01 out of 0.6

## 0.5.0 — 2026-12-28

### Nouveautés

- **server** : Search the YouTube Music catalogue with GET /v1/search
- **app** : Search the catalogue with filters and recent searches
- **app** : Search while typing
- **app** : Keep results while searching and cache recent searches
- **server** : Relay track audio resolved with yt-dlp
- **app** : Play tracks from search with a mini-player
- **app** : Prepare the next ten tracks ahead of time
- **app** : Edit the queue, shuffle and repeat while playing
- **app** : Show and reorder the queue
- **app** : Play next or add to the queue from search results
- **app** : Move shuffle and repeat into the player bar
- **app** : Close the touch keyboard when a search result is chosen
- **app** : Close the touch keyboard when scrolling search results
- **app** : Keep recent search results across app restarts
- **app** : Show playback in the system media controls
- **app** : Keep playing in the background on Android and iOS
- **app** : Add like and shuffle to the Android media controls
- **app** : Open a full-screen player from the mini player (US-PLAYER-03)
- **app** : Unfold the queue beside the full-screen player
- **app** : Control playback from the keyboard (US-PLAYER-04)
- **app** : Choose language, theme and reduced motion (US-SETTINGS-01..03)
- **app** : Resume playback where it stopped after a restart (US-PLAYER-06)
- **server** : Stream audio at the requested quality
- **app** : Choose the audio quality on Wi-Fi and on mobile data (US-PLAYER-05)
- **server** : Suggest searches while typing
- **app** : Suggest searches while typing (US-SEARCH-02)
- **server** : Serve album and artist pages (US-LIBRARY-05)
- **app** : Open album and artist pages from any track (US-LIBRARY-05)
- **server** : Read the account library with YouTube Data API (US-LIBRARY-01)
- **app** : Show the account library, kept on the device (US-LIBRARY-01)
- **server** : Open a playlist of the account with YouTube Data API (US-PLAYLIST-06)
- **app** : Open a playlist of the library, kept on the device (US-PLAYLIST-06)
- **server** : Like and unlike a track with YouTube Data API (US-LIBRARY-02)
- **app** : Keep changes made on the device in an outbox, replayed in order
- **app** : Like or unlike a track, even offline (US-LIBRARY-02)
- **app** : Swipe the player to change track, unfold the queue or minimize (US-PLAYER-09, US-PLAYER-10, US-QUEUE-06)
- **app** : Slide the neighbouring artwork in while swiping the full player (US-PLAYER-09)
- **app** : Tell whether the server can be reached, probed beyond the device network
- **app** : Show and announce an offline banner, send waiting changes on return (US-OFFLINE-05)
- **app** : Send a refused change again, from scratch
- **app** : Show the changes not synced yet, retry or forget them (US-OFFLINE-06)
- **app** : Disable an AppButton that has no action
- **app** : Add one form to create or edit a playlist (US-PLAYLIST-01, US-PLAYLIST-04)
- **app** : Choose the image of a playlist with image_picker
- **server** : Create a playlist and set its image (US-PLAYLIST-01)
- **app** : Strip the metadata of a playlist image
- **app** : Create a playlist from the library in a dialog (US-PLAYLIST-01)
- **app** : Crop the playlist image and rework the playlist form
- **app** : Keep the image of a created playlist on the device
- **server** : Update and delete a playlist (US-PLAYLIST-04)
- **app** : Edit and delete a playlist from its page (US-PLAYLIST-04)
- **app** : Show page actions as real buttons, icon and text (US-PLAYLIST-04)
- **server** : Add a track to a playlist (US-PLAYLIST-02)
- **app** : Add a track to a playlist from anywhere (US-PLAYLIST-02)
- **server** : Remove and move the tracks of a playlist (US-PLAYLIST-03)
- **app** : Remove and reorder the tracks of a playlist (US-PLAYLIST-03)
- **server** : Tell the copies of a playlist track apart
- **app** : Move duplicates, and open playlists from a 24-hour cache
- **app** : Edit the tracks of a playlist together (US-PLAYLIST-03)
- **app** : Drag the whole selection, and give bins their own red
- **app** : Save albums and artists to the library (US-LIBRARY-03)
- **app** : Keep artwork on the device for offline use
- **app** : Copy the sign-in code as soon as it is shown
- **app** : Sort and filter the library (US-LIBRARY-04)
- **server** : Give account tracks their album, artists and portraits
- **app** : Open the album and artists of liked and playlist tracks
- **app** : Download tracks and play them offline (US-OFFLINE-02)
- **app** : Download on Wi-Fi only, in their own quality (US-OFFLINE-03)
- **app** : Follow downloads in a notification and their own page
- **app** : Search the device when offline (US-SEARCH-03)
- **app** : Show the liked songs as an automatic playlist
- **app** : Show and limit the space downloads take (US-OFFLINE-04)
- **server** : Keep the audio of played tracks on a private server (US-PLAYER-11)

### Corrections

- **server** : Keep the access log rotating under uvicorn --reload
- **app** : Let debug builds play from the local dev server on Android
- **server** : Follow googlevideo redirects to another stream server
- **app** : Stop confusing the Windows accessibility bridge while playing
- **app** : Never use the previous account space while switching
- **app** : Rebuild account stores on every account switch
- **app** : Open the queue below the full player on phones
- Show sharp artwork
- **app** : Stop the player artwork flickering when the queue unfolds
- **app** : Regenerate the French texts of the playlist form
- **server** : Update the Python base image for the shadow-utils fix
- **app** : Never let a refused change overwrite a newer one
- **app** : Let a refused track be added to a playlist again
- **app** : Show the pending changes bar outside of a page
- **server** : Read up to 5,000 liked tracks
- **app** : Wait two minutes for the library, like a playlist
- **server** : Read the liked songs from the YouTube Music playlist
- **app** : Always confirm a lower storage limit
- **server** : Count a kept track once while its client finishes

### Documentation

- Record the anonymous catalogue search decision (ADR 0010)
- Add the search recette scenarios and record recent searches
- Describe playback through the server relay
- Add the queue acceptance scenarios
- Record background playback (ADR 0012, REC-PLAYER-004)
- Add the keyboard shortcuts acceptance scenario
- Record the display settings decision and acceptance scenarios
- Record the playback resume decision and acceptance scenario
- Record the audio quality decision and acceptance scenario
- Record the search suggestions criteria and acceptance scenario
- Record the catalog pages criteria, cache decision and scenarios
- Record the account library decision, criteria and scenarios
- **app** : List every data the app keeps in the privacy policy
- Add the story to open and play a playlist (US-PLAYLIST-06)
- Record how playlists open, with their scenarios (US-PLAYLIST-06)
- Record how liked tracks are sent from the outbox (US-LIBRARY-02)
- Add touch gestures for the player and the queue (US-PLAYER-09, US-PLAYER-10, US-QUEUE-06)
- Record the offline banner and the server probe (US-OFFLINE-05)
- Record the page of changes to sync (US-OFFLINE-06)
- Record how a playlist is created (ADR 0022)
- Record how a playlist is edited and deleted (ADR 0023)
- Record how a track is added to a playlist (ADR 0024)
- Record how playlist tracks are removed and moved (ADR 0025)
- Record playlist rows and the 24-hour playlist cache (ADR 0025)
- Describe the editing mode of a playlist (US-PLAYLIST-03)
- Record saved albums and the artwork cache (ADR 0026)
- Give the schema version of saved albums in ADR 0018
- Record the library sort and the credits of account tracks (ADR 0027)
- Record encrypted downloads (ADR 0028) and plan the server audio cache
- Record downloads on Wi-Fi only and their quality (ADR 0029)
- Record the downloads notification (ADR 0030)
- Raise the liked tracks limit to 5,000 (ADR 0018)
- Read the liked songs from the LM playlist (ADR 0031)
- Record the offline search (US-SEARCH-03)
- Describe the liked songs playlist
- Take the liked songs from YouTube Music in US-LIBRARY-01
- Record the downloads storage limit (US-OFFLINE-04, ADR 0032)
- Record the audio cache of a private server (US-PLAYER-11, ADR 0033)

### CI et build

- **repo** : Add dev.ps1 to run the server and the app in one command
- **app** : Exempt overrides from the positional parameter limit
- **app** : Mark shared_preferences_platform_interface as a dev dependency in the lockfile
- Ignore the test values gitleaks takes for API keys
- Run app tests and builds in parallel, cache Gradle
- **app** : Compile against Android 37 for the notifications

### Refactorisation

- **app** : Move ArtworkUrl into core/domain
- **server** : Share YouTube Data API requests between adapters
- **server** : Share YouTube Data API paging between adapters

## 0.2.0 — 2026-12-10

### Nouveautés

- **server** : Bootstrap FastAPI server with health and info endpoints
- **app** : Bootstrap Flutter client with design system and i18n
- **app** : Add code size checker for functions, classes and files
- **server** : Commit OpenAPI schema and check it is up to date
- **server** : Relay Google device sign-in without storing tokens
- **server** : Identify the signed-in account with GET /v1/me
- **app** : Add auth domain model
- **app** : Guard every route behind authentication
- **app** : Model device sign-in and session restore use cases
- **app** : Call the sign-in server and keep the session in secure storage
- **app** : Add the code sign-in screen behind the welcome button
- **app** : Keep the session open by renewing the access token
- **app** : Send the access token and replay once after a 401
- **app** : Ask to sign in again when the session expires
- **app** : Open the privacy policy, legal notice and accessibility statement without signing in
- **server** : Log requests with a truncated IP and keep logs 30 days
- **server** : Revoke the Google token at sign-out with POST /v1/auth/revoke
- **app** : Sign out after confirmation, erasing the session and revoking access
- **app** : Give each account its own encrypted database, named by an HMAC
- **app** : Open the account space at sign-in and lock it otherwise
- **app** : Erase the account space on request at sign-out, key first
- **app** : Offer to delete local data in the sign-out dialog, with its size
- **app** : Show the signed-in channel and switch account from home
- **server** : Adopt a contract-first OpenAPI 3.1 API with problem+json errors
- **server** : Add a hardened Docker image, smoke-tested and scanned in CI

### Corrections

- **server** : Write OpenAPI schema with LF line endings
- **app** : Drop a token renewal that finishes after the session changed
- **app** : Count the space size without following links
- **repo** : Generate a changelog that passes markdownlint

### Documentation

- Add Claude directives and per-theme conventions
- Split repo into app/ and server/, adopt Gitflow
- Add ADRs 0001-0002 and document CI, hooks and metrics
- Add project specification and domain glossary
- Merge project specification into a single document
- Add ADR 0003 for OAuth device flow relayed by the server
- Accept ADR 0003
- Add the GDPR processing registry and data map
- Add ADR 0004 on the GDPR-compliant server access log
- Renumber the server access log ADR to 0005
- Relay token revocation through the server and add the sign-out scenario
- Add ADR 0006 on encrypted local spaces per account
- Add the account switch scenario and record local spaces in the GDPR registry
- Add the sign-out erase scenario and record on-request deletion
- Add the account switch scenario and explain the channel choice
- Quote the channel name placeholder in REC-AUTH-010

### CI et build

- Add GitHub Actions pipeline, Dependabot and lefthook hooks
- Publish releases minimally from a vX.Y.Z tag on main
- **app** : Install libsecret for the Linux build
