
#pragma once

#include <gui/view.h>

typedef struct DesktopBootView DesktopBootView;

DesktopBootView* desktop_boot_view_alloc(void);
void desktop_boot_view_free(DesktopBootView* instance);
View* desktop_boot_view_get_view(DesktopBootView* instance);
