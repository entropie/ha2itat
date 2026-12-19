# Mediacenter

Das Plugin liest Kapitel aus `Ha2itat.media_path("media")`. Eine Reihe ist
ein Verzeichnis, ein Kapitel ein nummeriertes Unterverzeichnis wie
`silvesterangst/0-intro`. Namen dürfen Buchstaben (ASCII), Ziffern,
Bindestriche und Unterstriche enthalten.

Zum Kapitel `0-intro` gehören `intro.mp4`, `intro-720p.mp4`, `intro.srt`
und `intro.ass` sowie die entsprechenden Dateien mit dem Stamm
`intro-portrait`. Ein Kapitel benötigt mindestens eine der MP4-Dateien.
Die Zahl vor dem ersten Bindestrich bestimmt die Reihenfolge.

Der Adapter liefert mit `all` alle Kapitel, mit `published` die freigegebenen
und mit `find(collection, slug)` ein einzelnes Kapitel unabhängig vom Status.
Die Verwaltung unter `/backend/mediacenter` ist Admins vorbehalten.
Die Datei `.published` im Kapitelverzeichnis gibt das gesamte Kapitel frei.
Beim Austausch von Dateien in einem veröffentlichten Kapitel gilt die Freigabe
weiter. Vor einem Austausch bei Bedarf die Veröffentlichung zurücknehmen.

Löschen entfernt die Freigabe, alle erkannten MP4-Dateien und Untertitel.
Andere Dateien und die Verzeichnisse bleiben erhalten. Es gibt keinen Papierkorb.

Die öffentliche App wird im Hostprojekt unter `/media` eingebunden.
Das Medienverzeichnis muss außerhalb statischer Webserver-Freigaben bleiben.
Ein Reverse Proxy muss die Cache-Control-Header der App beachten.
