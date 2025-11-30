#ifndef FLUTTER_quizz_appLICATION_H_
#define FLUTTER_quizz_appLICATION_H_

#include <gtk/gtk.h>

G_DECLARE_FINAL_TYPE(MyApplication, quizz_application, MY, APPLICATION,
                     GtkApplication)

/**
 * quizz_application_new:
 *
 * Creates a new Flutter-based application.
 *
 * Returns: a new #MyApplication.
 */
MyApplication* quizz_application_new();

#endif  // FLUTTER_quizz_appLICATION_H_
