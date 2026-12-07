#ifndef DUMSTUBE_LOGO_MATCH_H
#define DUMSTUBE_LOGO_MATCH_H
#include <stdbool.h>
#include <stddef.h>
#include <string.h>

static inline bool DTIsLogoAsset(const char *name) {
    if (!name) return false;
    static const char *const logos[] = {
        "youtube_logo", "youtube_logo_dark", "youtube_logo_light",
        "youtube_logo_black", "youtube_logo_white", "youtube_premium_logo",
        "youtube_premium_logo_dark", "youtube_premium_logo_light",
        "youtube_premium_logo_black", "youtube_premium_logo_white",
    };
    for (size_t i = 0; i < sizeof logos / sizeof *logos; i++)
        if (!strcmp(name, logos[i])) return true;
    return false;
}

static inline bool DTIsWordmark(const char *description) {
    if (!description) return false;
    const char *name = strstr(description, "Resources: ");
    if (!name) return false;
    name += strlen("Resources: ");
    size_t n = strcspn(name, ")> ,");
    char token[64];
    if (n == 0 || n >= sizeof token) return false;
    memcpy(token, name, n);
    token[n] = '\0';
    if (n > 4 && !strcmp(token + n - 4, ".png")) token[n - 4] = '\0';
    return DTIsLogoAsset(token);
}
#endif
