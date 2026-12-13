This plugin adds autocomplete suggestions to the Roblox Studio script editor for ModuleScripts (via 
require) and Services (via GetService). Just begin typing the name of a ModuleScript or a Service and
select it from the autocomplete list.

<div align="center">

https://github.com/user-attachments/assets/4fc16a8a-a3ed-4418-bec8-665638bc5f1c

</div>

### Useful features

-   Supports require aliases (see [DevForum post](https://devforum.roblox.com/t/require-by-string-aliases-now-available/5022154))
-   Automatically uses relative require paths when an imported module is a sibling or descendant
-   GetService completion options are automatically kept up-to-date using ReflectionService
-   Network boundaries and common practices for locating server/client-specific code are respected;
    for example, inaccessible server modules are not suggested from client scripts
-   Suggestions are sensitive to Luau syntax/context; for example, they will not appear while typing
    in comments or strings other than in the expression parts of interpolated strings
-   Modules that are descendants of folders with names typically used by package managers
    ('node_modules' and '\_Index') are removed from autocomplete suggestions
-   When there are multiple modules with the same name, a minimal disambiguation path will be displayed
-   Comment directives/hot comments at the top of the file (such as `--!strict`) are respected when
    inserting code

### Installing the plugin

You can get a pre-built version of the plugin in Releases or via the 
[Roblox Creator Store](https://create.roblox.com/store/asset/18297441605/Auto-Import). Alternatively,
follow the steps below to build it yourself, then add it to your local plugins folder.

### Building the plugin

To build this plugin yourself:

1. Clone the repo
2. Install [rokit](https://github.com/rojo-rbx/rokit), then run `rokit install` in the repo
3. Run `scripts/build.sh`, which adds it as a local plugin
4. Reload Studio if it was open

To test local changes to the plugin, run `scripts/dev.sh` with the `Reload plugins on
file changed` setting enabled in Studio. This will hot-reload the plugin as you make edits.

