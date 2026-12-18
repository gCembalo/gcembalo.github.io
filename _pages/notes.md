---
permalink: /notes/
title: "Lecture Notes"
author_profile: true
---

<style>
.notes-jump { margin: 0.5em 0 1.5em; line-height: 2; }
.notes-jump a { white-space: nowrap; }
.notes-table-wrap { overflow-x: auto; margin-bottom: 2em; }
.notes-table { width: 100%; border-collapse: collapse; font-size: 0.85em; }
.notes-table th, .notes-table td { padding: 0.35em 0.6em; text-align: left; vertical-align: top; border-bottom: 1px solid var(--global-border-color, #ddd); }
.notes-table thead th { border-bottom: 2px solid var(--global-border-color, #ddd); }
.notes-table .notes-section-row th { padding-top: 1em; font-size: 0.95em; text-transform: uppercase; letter-spacing: 0.04em; opacity: 0.75; }
.notes-table .soon { opacity: 0.6; font-style: italic; }
.note-entry { margin-bottom: 1.8em; }
.note-entry h3 { margin-bottom: 0.2em; }
.note-meta { margin: 0 0 0.5em; }
.note-badge { display: inline-block; padding: 0 0.55em; margin-right: 0.3em; font-size: 0.75em; border: 1px solid var(--global-border-color, #ccc); border-radius: 1em; }
.note-warning { padding: 0.4em 0.8em; border-left: 3px solid #d9534f; }
.note-links { margin: 0.4em 0; font-size: 0.9em; }
.note-entry details { font-size: 0.9em; margin-top: 0.4em; }
</style>

I collect all my lecture notes on this page. The notes are grouped by topic: start from the overview table, then read the section of the course you are interested in.

**Disclaimer.** These notes were written by a student for personal use and no professor has reviewed them. They may contain errors and are in no way a substitute for attending lectures: use them as a starting point to write your own notes. You can read the full disclaimer and the purposes of these notes [here](/why/).

<!--<nav class="notes-jump">
{%- for sec in site.data.notes.sections -%}
<a href="#{{ sec.id }}">{{ sec.title }}</a>{% unless forloop.last %} · {% endunless %}
{%- endfor -%}
</nav>-->

## Overview

<div class="notes-table-wrap">
    <table class="notes-table">
    <thead>
        <tr><th>Course</th><th>Level</th><th>Lang.</th><th>Updated</th><th>Files</th></tr>
    </thead>
    <tbody>
        {%- for sec in site.data.notes.sections -%}
        <tr class="notes-section-row"><th colspan="5"><a href="#{{ sec.id }}">{{ sec.title }}</a></th></tr>
        {%- for c in sec.courses -%}
        {%- assign upd = site.data.notes_dates[c.id] | default: c.updated -%}
        <tr>
            <td><a href="#{{ c.id }}">{{ c.title }}</a></td>
            <td>{{ c.level | default: "-" }}</td>
            <td>{{ c.lang | default: "-" }}</td>
            <td>{% if upd %}{{ upd | date: "%b %Y" }}{% else %}-{% endif %}</td>
            <td>
                {%- if c.soon -%}
                <span class="soon">coming soon</span>
                {%- else -%}
                <a href="{{ c.url }}">{{ c.url_label | default: "PDF" }}</a>
                {%- endif -%}
                {%- for l in c.links %} · <a href="{{ l.url }}">{{ l.label }}</a>{% endfor -%}
            </td>
        </tr>
        {%- endfor -%}
        {%- endfor -%}
        </tbody>
    </table>
</div>

{% for sec in site.data.notes.sections %}
<h2 id="{{ sec.id }}">{{ sec.title }}</h2>

{% for c in sec.courses %}
{%- assign upd = site.data.notes_dates[c.id] | default: c.updated %}
    <div class="note-entry" id="{{ c.id }}">
        <h3>{% if c.url %}<a href="{{ c.url }}">{{ c.title }}</a>{% else %}{{ c.title }}{% endif %}</h3>
        <p class="note-meta">
            {%- if c.level %}<span class="note-badge">{{ c.level }}</span>{% endif -%}
            {%- if c.lang %}<span class="note-badge">{{ c.lang }}</span>{% endif -%}
            {%- if upd %}<span class="note-badge">Last update: {{ upd | date: "%B %-d, %Y" }}</span>{% endif -%}
            {%- if c.soon %}<span class="note-badge">coming soon</span>{% endif -%}
        </p>
        {% if c.warning %}<p class="note-warning"><strong>{{ c.warning }}</strong></p>{% endif %}
        {{ c.desc | markdownify }}
        {% if c.links %}<p class="note-links">{% for l in c.links %}<a href="{{ l.url }}">{{ l.label }}</a>{% unless forloop.last %} · {% endunless %}{% endfor %}</p>{% endif %}
        {% if c.refs %}<details><summary>References and credits</summary>
        {{ c.refs | markdownify }}
        </details>{% endif %}
    </div>
{% endfor %}
{% endfor %}