using Toybox.System;
using Toybox.Lang;

module Logger {
    // Set to false for production builds to save battery and CPU
    // To disable logging: change this to false before building release version
    const DEBUG = true;
    
    // Debug log - only prints if DEBUG is enabled
    function debug(message) {
        if (DEBUG) {
            System.println(message);
        }
    }
}

