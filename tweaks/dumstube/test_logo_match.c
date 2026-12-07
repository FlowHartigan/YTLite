#include "LogoMatch.h"
#include <assert.h>

int main(void) {
    assert(DTIsWordmark("<UIImage Resources: youtube_logo) @3x>"));
    assert(DTIsWordmark("<UIImage Resources: youtube_logo_dark) @3x>"));
    assert(DTIsWordmark("<UIImage Resources: youtube_premium_logo) @3x>"));
    assert(DTIsWordmark("<UIImage Resources: youtube_premium_logo_white) @3x>"));
    assert(!DTIsWordmark("<UIImage Resources: youtube_logo_badge)>"));
    assert(!DTIsWordmark("<UIImage Resources: shorts_logo)>"));
    assert(!DTIsWordmark("<UIImage Resources: youtube_logo_dark_alt)>"));
    assert(DTIsWordmark("<UIImage Resources: youtube_logo_light.png) @2x>"));
    assert(DTIsWordmark("<UIImage Resources: youtube_premium_logo_dark, renderingMode=original>"));
    assert(DTIsLogoAsset("youtube_logo_dark"));
    assert(!DTIsLogoAsset("youtube_logo_badge"));
    assert(!DTIsWordmark("https://example.invalid/youtube_logo.png"));
    assert(!DTIsWordmark(""));
    assert(!DTIsWordmark(NULL));
}
