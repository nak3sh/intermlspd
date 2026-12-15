# intermlspd

Ein deutschsprachiges FiveM-Resource für fiktive LSPD-Bewerbungen. Spielende sprechen einen NPC an und reichen einen Google-Docs-Link über das Ingame-Formular ein. Der Server leitet ihn zusammen mit dem Anzeigenamen an Discord weiter.

## Einrichtung

1. Kopiere den Ordner `intermlspd/` samt Inhalt in den Ressourcenordner deines FiveM-Servers.
2. Lege einen Discord-Webhook in einem nicht öffentlichen Bewerbungskanal an.
3. Ergänze deine private Server-Konfiguration:

   ```cfg
   set intermlspd_webhook "https://discord.com/api/webhooks/…"
   ensure intermlspd
   ```

   Nutze `set`, nicht `setr`: Der Webhook gehört weder in eine clientseitige Datei noch ins Repository. Bei einem bereits veröffentlichten Webhook: In Discord widerrufen und ersetzen.
4. Passe Koordinaten, Ausrichtung und NPC-Modell in `intermlspd/config.lua` an. Das Resource nutzt das vorhandene `notify`-Event für Ingame-Rückmeldungen. Ohne kompatibles Benachrichtigungs-Resource sind diese Meldungen nicht sichtbar.

## Verwenden und prüfen

- Gehe zum NPC und drücke die Interaktionstaste (standardmäßig **E**).
- Gib einen direkten Google-Docs-Dokumentlink ein (höchstens 100 Zeichen). Stelle sicher, dass das Team das Dokument öffnen darf.
- Prüfe, dass eine Testbewerbung im vorgesehenen Discord-Kanal ankommt und die Ingame-Rückmeldung erst nach erfolgreicher Zustellung erscheint.
- Prüfe außerdem, dass sich das Formular per **Esc** oder Schließen-Schaltfläche schließen lässt und der Spielfokus wiederhergestellt wird.

Versendet werden nur Anzeigename und Bewerbungslink, keine Steam-, Lizenz- oder Discord-Kennungen. Die Resource setzt keine Vorlagen für Vertraulichkeit oder Aufbewahrung im Discord-Kanal durch.
