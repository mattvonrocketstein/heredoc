{%if config.theme.collapse_navigation%}
MkdocsToggleSidebarPlugin.setNavigationVisibility(false);
{%endif%}

els=document.querySelectorAll('#toc_inlined_container a').forEach(element => { element.addEventListener('click', function(event) { toggle_article_toc() }); });

const tocContainer = document.querySelectorAll('#toc_inlined_container, #toc_inlined_tags').forEach(element => {
if (element) {
  element.addEventListener('mouseleave', function() {
    this.style.display = 'none';
  });
}})