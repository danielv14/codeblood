# The site

One page and a 404, built by a small program in Blood with its package `html`. There is no JavaScript: what moves with the scrolling is CSS (`animation-timeline`), and a browser without it shows the page still and whole. Cloudflare Workers serves the files in `dist` as they are, with no code of ours running there.

```
./build.sh                  puts the site in dist
npx wrangler dev            shows what is in dist on this computer, as Cloudflare would
npx wrangler deploy         puts what is in dist on codeblood.wernberg.dev
```

Before `deploy`, set `CLOUDFLARE_ACCOUNT_ID` to the account that has the domain. Then it can't end up in another one that the computer is logged in to.

It needs Blood 0.0.30 and Clang, as the app does.

- `words.blood` has all that the page says, also the name of the command and the address of the repository.
- `blood.blood` draws the cells, the pulse, and the tube that fills as the page is read.
- `settings.blood` has the settings that one can try, and the small editor that they change. They are called what they are in the app, and are on or off as they are there at the start.
- `page.blood` puts it together, and `public/site.css` is how it looks. The colours are those in the app's `app/show/look/theme.blood`.
- `public/img` has each picture four times: dark and light, and both in a smaller size too. They come from the app itself, in the themes `own` and `latte`, and `pictures.sh` takes them anew. They show an open repository and nothing of ours, since anybody can see them.
- `public/img/small` has the pictures of the list "Also in its veins", dark and light. `small.sh` takes all of them anew, or one, over a made-up project that it makes itself.
- `public/card.png` is what those who share a link see: the top of the page at 1200x630, with only the headline in it. Take a new one when the headline changes.
