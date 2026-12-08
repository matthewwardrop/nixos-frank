{ config
, lib
, pkgs
, modulesPath
, ...
}:
{
  services.flatpak.packages = [
    "com.belmoussaoui.ashpd.demo"
    "com.discordapp.Discord"
    "com.github.wwmm.easyeffects"
    "com.jeffser.Alpaca"
    "com.jeffser.Alpaca.Plugins.Ollama"
    "com.prusa3d.PrusaSlicer"
    "com.rustdesk.RustDesk"
    "de.haeckerfelix.Fragments"
    "de.schmidhuberj.tubefeeder"
    "dev.serebit.Waycheck"
    "io.mrarm.mcpelauncher"
    "org.audacityteam.Audacity"
    "org.blender.Blender"
    "org.freecad.FreeCAD"
    "org.freedesktop.Bustle"
    "org.gnome.dspy"
    "org.musescore.MuseScore"
    "org.zrythm.Zrythm"
    "page.kramo.Sly"
  ];
}
