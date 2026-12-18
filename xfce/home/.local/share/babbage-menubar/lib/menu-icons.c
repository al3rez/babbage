/* Panel menu icons at 1.5x. GtkImageMenuItem (the Applications menu's items, via garcon-gtk and
   libxfce4ui) forces its image to 16px (gtk_image_set_pixel_size(image, 16) in
   gtk_image_menu_item_set_image), and GTK3 doesn't scale that at 144 DPI, so the menu showed 16px
   icons next to 1.5x text. Preloaded into xfce4-panel only: after GTK sets the image, it gets
   24px instead (16 x 1.5), rendered sharp by the icon theme. */
#define _GNU_SOURCE
#include <dlfcn.h>
#define MENU_PX 24
void gtk_image_menu_item_set_image(void *item, void *image) {
  static void (*real)(void *, void *);
  static void (*set_px)(void *, int);
  static unsigned long (*image_type)(void);
  static int (*is_a)(void *, unsigned long);
  if (!real) {
    real = dlsym(RTLD_NEXT, "gtk_image_menu_item_set_image");
    set_px = dlsym(RTLD_NEXT, "gtk_image_set_pixel_size");
    image_type = dlsym(RTLD_NEXT, "gtk_image_get_type");
    is_a = dlsym(RTLD_NEXT, "g_type_check_instance_is_a");
  }
  real(item, image);
  if (image && is_a(image, image_type()))
    set_px(image, MENU_PX);
}
