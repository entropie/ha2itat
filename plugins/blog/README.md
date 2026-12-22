# Blog

So, you want to blog? Join the club! This plugin provides all the
digital ink and paper you'll need to share your thoughts with the
world, or at least, with whoever stumbles upon your site.

## What it Does

The Blog plugin allows you to create, manage, and display blog posts.
It's designed to be straightforward but flexible enough for your
musings, rants, and groundbreaking manifestos.

Key features include:

*   **Markdown Support:** Write your posts in Markdown, because who has time for complicated editors?
*   **Image Handling:** Easily add images to your posts to make them less text-wall-y.
*   **Tags:** Organize your posts with tags, making it easier for readers (and you) to find specific topics.
*   **Drafts & Publication:** Write now, publish later. Or never. We don't judge.
*   **Internationalization (i18n):** Supports writing posts in multiple languages.

So go ahead, start blogging! The internet awaits your wisdom.

## Post exports

Enabling the blog plugin registers a Rack middleware for GET and HEAD
requests to `/post/:slug.txt` (UTF-8 plain text) and `/post/:slug.pdf`
(A4 PDF). The regular post action handles access and rendering first.
Wrap the article in `#post` and use `.post-head` for the title and byline.
The export excludes images, media, navigation and editing controls.

The PDF renderer needs the `weasyprint` executable and fonts, provided by
the ha2itat Nix shell. The frontend plugin entry imports `assets/print.css`
for browser printing. Rebuild the frontend after enabling the plugin.

## Optional project forms

Put a Haml partial named `form.html.haml` next to the project's template
in `media/templates/<name>/`. Register it in `config/h2-ext.rb` after the
blog plugin loads. For example, a recipe template might use:

```ruby
Plugins::Blog.register_template_form(:recipe, fields: %i[servings prep_time])
```

The partial receives `post` (nil on creation) and renders the extra inputs
inside the existing form. Use the field names as input names. Each field
is an optional string, stored on the post and preserved across publishing.
Choose unique names that do not overlap with built-in post attributes.
Only the selected template receives submitted values.

For custom processing, register `handler: MyForm` and optionally
`transient: %i[previous_value]`. The handler receives the previous post
and mutable field values in its constructor, followed by
`after_save(post, adapter)` on success. Transient values are never stored.
