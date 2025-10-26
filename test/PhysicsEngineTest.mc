using Toybox.Test;
using Toybox.Lang;

(:test)
class PhysicsEngineTest {
    
    // Test basic speed calculation with known inputs
    (:test)
    function testBasicSpeedCalculation(logger) {
        // Create a test rider profile
        var bikeProfile = BikeProfile.getBikeProfile("road");
        var wheelsetFactor = BikeProfile.getWheelsetFactor("medium");
        var riderProfile = new RiderProfile(75.0, 175.0, 8.0, bikeProfile, wheelsetFactor);
        
        // Create physics engine
        var engine = new PhysicsEngine(riderProfile, 0.0, 0.0);
        
        // Test with 200W power and 90 RPM cadence
        var speed = engine.calculateSpeed(200, 90, 0);
        
        // Speed should be positive and reasonable (between 5-15 m/s for 200W)
        Test.assert(speed > 5.0);
        Test.assert(speed < 15.0);
        logger.debug("Speed at 200W: " + speed + " m/s");
        
        return true;
    }
    
    // Test speed increases with more power
    (:test)
    function testSpeedIncreasesWithPower(logger) {
        var bikeProfile = BikeProfile.getBikeProfile("road");
        var wheelsetFactor = BikeProfile.getWheelsetFactor("medium");
        var riderProfile = new RiderProfile(75.0, 175.0, 8.0, bikeProfile, wheelsetFactor);
        
        var engine = new PhysicsEngine(riderProfile, 0.0, 0.0);
        
        // Calculate speed at different power levels
        var speed100 = engine.calculateSpeed(100, 90, 0);
        var speed200 = engine.calculateSpeed(200, 90, 10);
        var speed300 = engine.calculateSpeed(300, 90, 20);
        
        // Speed should increase with power
        Test.assert(speed200 > speed100);
        Test.assert(speed300 > speed200);
        
        logger.debug("Speed at 100W: " + speed100 + " m/s");
        logger.debug("Speed at 200W: " + speed200 + " m/s");
        logger.debug("Speed at 300W: " + speed300 + " m/s");
        
        return true;
    }
    
    // Test coast down behavior
    (:test)
    function testCoastDown(logger) {
        var bikeProfile = BikeProfile.getBikeProfile("road");
        var wheelsetFactor = BikeProfile.getWheelsetFactor("medium");
        var riderProfile = new RiderProfile(75.0, 175.0, 8.0, bikeProfile, wheelsetFactor);
        
        var engine = new PhysicsEngine(riderProfile, 0.0, 0.0);
        
        // Build up some speed first
        engine.calculateSpeed(200, 90, 0);
        var speedWithPower = engine.getCurrentSpeed();
        
        // Coast down (no power)
        var speedAfterCoast = engine.calculateCoastDown(1);
        
        // Speed should decrease during coast down
        Test.assert(speedAfterCoast < speedWithPower);
        Test.assert(speedAfterCoast >= 0.0);
        
        logger.debug("Speed with power: " + speedWithPower + " m/s");
        logger.debug("Speed after coast: " + speedAfterCoast + " m/s");
        
        return true;
    }
    
    // Test gradient effects
    (:test)
    function testGradientEffects(logger) {
        var bikeProfile = BikeProfile.getBikeProfile("road");
        var wheelsetFactor = BikeProfile.getWheelsetFactor("medium");
        var riderProfile = new RiderProfile(75.0, 175.0, 8.0, bikeProfile, wheelsetFactor);
        
        // Flat gradient
        var engineFlat = new PhysicsEngine(riderProfile, 0.0, 0.0);
        var speedFlat = engineFlat.calculateSpeed(200, 90, 0);
        
        // Uphill gradient
        var engineUphill = new PhysicsEngine(riderProfile, 5.0, 0.0);
        var speedUphill = engineUphill.calculateSpeed(200, 90, 0);
        
        // Speed should be lower uphill
        Test.assert(speedUphill < speedFlat);
        
        logger.debug("Speed on flat: " + speedFlat + " m/s");
        logger.debug("Speed uphill (5%): " + speedUphill + " m/s");
        
        return true;
    }
}

