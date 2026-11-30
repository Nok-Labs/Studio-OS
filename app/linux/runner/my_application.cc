#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// App chrome, not Adwaita's @theme_bg_color. A stock GtkHeaderBar always
// inherits the desktop theme, which is why it reads as "a GNOME app".
static void apply_header_bar_css() {
  const gchar* css =
      "headerbar {"
      "  min-height: 40px;"
      "  padding: 4px 8px;"
      "  background-image: none;"
      "  background-color: #111113;"
      "  border-bottom: 1px solid #27272A;"
      "  box-shadow: none;"
      "}"
      "headerbar .brand {"
      "  font-weight: 600;"
      "  font-size: 13px;"
      "  color: #FAFAFA;"
      "}"
      "headerbar button {"
      "  min-width: 28px;"
      "  min-height: 28px;"
      "  padding: 0;"
      "  border: none;"
      "  border-radius: 6px;"
      "  background: transparent;"
      "  box-shadow: none;"
      "  color: #A1A1AA;"
      "}"
      "headerbar button:hover { background-color: #26262A; color: #FAFAFA; }"
      "headerbar button:active { background-color: #303034; }"
      "headerbar button.close:hover { background-color: #EF4444; color: "
      "#FAFAFA; }"
      "headerbar:backdrop { background-color: #111113; }";

  GtkCssProvider* provider = gtk_css_provider_new();
  gtk_css_provider_load_from_data(provider, css, -1, nullptr);
  gtk_style_context_add_provider_for_screen(
      gdk_screen_get_default(), GTK_STYLE_PROVIDER(provider),
      GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
  g_object_unref(provider);
}

static void on_minimize_clicked(GtkButton*, GtkWindow* window) {
  // GTK3's name for "minimize"; some Wayland compositors may ignore it.
  gtk_window_iconify(window);
}

static void on_close_clicked(GtkButton*, GtkWindow* window) {
  gtk_window_close(window);
}

static void update_maximize_icon(GtkWindow* window) {
  auto* button =
      GTK_WIDGET(g_object_get_data(G_OBJECT(window), "maximize-button"));
  if (button == nullptr) return;
  gtk_button_set_image(
      GTK_BUTTON(button),
      gtk_image_new_from_icon_name(gtk_window_is_maximized(window)
                                       ? "window-restore-symbolic"
                                       : "window-maximize-symbolic",
                                   GTK_ICON_SIZE_BUTTON));
}

static void on_maximize_clicked(GtkButton*, GtkWindow* window) {
  if (gtk_window_is_maximized(window)) {
    gtk_window_unmaximize(window);
  } else {
    gtk_window_maximize(window);
  }
}

static void on_maximized_notify(GObject* object, GParamSpec*, gpointer) {
  update_maximize_icon(GTK_WINDOW(object));
}

static GtkWidget* new_title_button(const gchar* icon_name,
                                   const gchar* tooltip,
                                   const gchar* css_class,
                                   GtkWindow* window,
                                   GCallback callback) {
  GtkWidget* button =
      gtk_button_new_from_icon_name(icon_name, GTK_ICON_SIZE_BUTTON);
  gtk_widget_set_tooltip_text(button, tooltip);
  // Title buttons must never steal or retain keyboard focus from Flutter view.
  gtk_widget_set_can_focus(button, FALSE);
  gtk_widget_set_focus_on_click(button, FALSE);
  if (css_class != nullptr) {
    gtk_style_context_add_class(gtk_widget_get_style_context(button), css_class);
  }
  g_signal_connect(button, "clicked", callback, window);
  return button;
}

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  apply_header_bar_css();

  if (use_header_bar) {
    GtkWidget* header_bar = gtk_header_bar_new();
    gtk_widget_set_can_focus(header_bar, FALSE);
    GtkHeaderBar* bar = GTK_HEADER_BAR(header_bar);

    // App name centred as text; no logo, no icon.
    GtkWidget* title = gtk_label_new("Studio OS");
    gtk_style_context_add_class(gtk_widget_get_style_context(title), "brand");
    gtk_header_bar_set_custom_title(bar, title);

    // Controls grouped on the right, like a normal desktop app.
    GtkWidget* maximize = new_title_button(
        "window-maximize-symbolic", "Maximize", nullptr, window,
        G_CALLBACK(on_maximize_clicked));
    g_object_set_data(G_OBJECT(window), "maximize-button", maximize);
    g_signal_connect(window, "notify::is-maximized",
                     G_CALLBACK(on_maximized_notify), nullptr);

    gtk_header_bar_pack_end(
        bar, new_title_button("window-close-symbolic", "Close", "close",
                              window, G_CALLBACK(on_close_clicked)));
    gtk_header_bar_pack_end(bar, maximize);
    gtk_header_bar_pack_end(
        bar, new_title_button("window-minimize-symbolic", "Minimize", nullptr,
                              window, G_CALLBACK(on_minimize_clicked)));

    gtk_window_set_title(window, "Studio OS");
    gtk_window_set_titlebar(window, header_bar);
    gtk_widget_show_all(header_bar);
  } else {
    gtk_window_set_title(window, "Studio OS");
  }

  gtk_window_set_default_size(window, 1280, 720);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  gtk_widget_set_can_focus(GTK_WIDGET(view), TRUE);
  GdkRGBA background_color;
  // Match the app's dark background so the pre-first-frame flash isn't black.
  gdk_rgba_parse(&background_color, "#111113");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}
