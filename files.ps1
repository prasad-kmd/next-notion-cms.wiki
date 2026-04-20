$root = "next-notion-cms.wiki"

$paths = @(
"Home.md",

"Getting-Started/Prerequisites.md",
"Getting-Started/Installation.md",
"Getting-Started/Quick-Start-Guide.md",
"Getting-Started/First-Content.md",

"Notion-CMS/Database-Schema-Reference.md",
"Notion-CMS/Content-Types-Guide.md",
"Notion-CMS/Authors-Database-Setup.md",
"Notion-CMS/Notion-Block-Support.md",
"Notion-CMS/Migration-from-Git-Based-CMS.md",

"Authentication-&-Database/Better-Auth-Configuration.md",
"Authentication-&-Database/Supabase-Setup-Guide.md",
"Authentication-&-Database/Drizzle-ORM-Migrations.md",
"Authentication-&-Database/OAuth-Providers-Setup.md",
"Authentication-&-Database/User-Preferences-Sync.md",

"Configuration/Environment-Variables-Reference.md",
"Configuration/Next.js-Config-Options.md",
"Configuration/Tailwind-Customization.md",
"Configuration/Security-Headers-&-CSP.md",

"Frontend-&-Components/Component-Library.md",
"Frontend-&-Components/Shiki-Syntax-Highlighting.md",
"Frontend-&-Components/KaTeX-Math-Rendering.md",
"Frontend-&-Components/Interactive-Quizzes-Guide.md",
"Frontend-&-Components/Design-System-&-Theming.md",

"Development/Project-Structure-Deep-Dive.md",
"Development/Adding-New-Features.md",
"Development/Testing-Strategy.md",
"Development/Debugging-Tips.md",
"Development/Performance-Optimization.md",

"Deployment/Vercel-Deployment-Guide.md",
"Deployment/Custom-Domain-Setup.md",
"Deployment/ISR-&-Caching-Strategy.md",
"Deployment/Rollback-Procedures.md",

"Troubleshooting/Common-Errors-&-Fixes.md",
"Troubleshooting/Notion-API-Issues.md",
"Troubleshooting/Auth-Flow-Problems.md",
"Troubleshooting/Performance-Debugging.md",

"Advanced-Topics/Custom-Content-Transformers.md",
"Advanced-Topics/Extending-the-Authors-System.md",
"Advanced-Topics/Adding-New-OAuth-Providers.md",
"Advanced-Topics/Custom-Block-Renderers.md",

"Contributing/Code-Style-Guide.md",
"Contributing/Pull-Request-Process.md",
"Contributing/Issue-Reporting-Template.md",
"Contributing/Documentation-Guidelines.md",

"Changelog-&-Roadmap/Version-History.md",
"Changelog-&-Roadmap/Upcoming-Features.md",
"Changelog-&-Roadmap/Breaking-Changes.md"
)

foreach ($path in $paths) {
    $fullPath = Join-Path $root $path
    $dir = Split-Path $fullPath -Parent
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    New-Item -ItemType File -Path $fullPath -Force | Out-Null
}