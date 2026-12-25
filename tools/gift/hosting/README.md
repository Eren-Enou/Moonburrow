Template for the recommended host (docs/GIFT_DELIVERY.md, "Hosting: the
recommendation"). Nothing here uploads anything. Only Eren deploys, after
saying so.

    public/
      robots.txt          User-agent: * / Disallow: /
      404.html            one quiet line, no names
      <ADDRESS-PART>/     the whole page/ folder from gift_package.py

`firebase.json` sends noindex and no-referrer on everything and never uploads
an APK (Spark refuses them): the page links the Google Drive copy instead
(`gift_package.py --apk-url`). `tools/gift_hosting.py` builds this folder.
