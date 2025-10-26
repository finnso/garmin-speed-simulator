using Toybox.Application;
using Toybox.WatchUi;

// Main application class for Garmin Speed Simulator
class GarminSpeedSimulatorApp extends Application.AppBase {
    
    function initialize() {
        AppBase.initialize();
    }

    // Return the initial view (data field)
    function getInitialView() {
        return [new SpeedSimulatorView()];
    }
}

// Helper function to get the app instance
function getApp() as GarminSpeedSimulatorApp {
    return Application.getApp() as GarminSpeedSimulatorApp;
}