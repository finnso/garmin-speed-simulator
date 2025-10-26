using Toybox.Test;
using Toybox.Lang;

(:test)
class BikeProfileTest {
    
    // Test bike profile caching
    (:test)
    function testBikeProfileCaching(logger) {
        var profile1 = BikeProfile.getBikeProfile("road");
        var profile2 = BikeProfile.getBikeProfile("road");
        
        // Should return the same cached instance
        Test.assert(profile1 == profile2);
        
        logger.debug("Road profile cached successfully");
        
        return true;
    }
    
    // Test different bike types have different characteristics
    (:test)
    function testBikeTypeDifferences(logger) {
        var roadProfile = BikeProfile.getBikeProfile("road");
        var ttProfile = BikeProfile.getBikeProfile("tt");
        var mtbProfile = BikeProfile.getBikeProfile("mtb");
        
        // TT should have lower drag than road
        Test.assert(ttProfile.dragCoefficient < roadProfile.dragCoefficient);
        
        // MTB should have higher drag than road
        Test.assert(mtbProfile.dragCoefficient > roadProfile.dragCoefficient);
        
        logger.debug("Road drag: " + roadProfile.dragCoefficient);
        logger.debug("TT drag: " + ttProfile.dragCoefficient);
        logger.debug("MTB drag: " + mtbProfile.dragCoefficient);
        
        return true;
    }
    
    // Test wheelset factor calculation
    (:test)
    function testWheelsetFactors(logger) {
        var light = BikeProfile.getWheelsetFactor("light");
        var medium = BikeProfile.getWheelsetFactor("medium");
        var heavy = BikeProfile.getWheelsetFactor("heavy");
        
        Test.assertEqual(light, 0.9);
        Test.assertEqual(medium, 1.0);
        Test.assertEqual(heavy, 1.1);
        
        // Light should be less than heavy
        Test.assert(light < heavy);
        
        logger.debug("Wheelset factors - Light: " + light + ", Medium: " + medium + ", Heavy: " + heavy);
        
        return true;
    }
    
    // Test default bike type
    (:test)
    function testDefaultBikeType(logger) {
        var defaultProfile = BikeProfile.getBikeProfile("unknown");
        var roadProfile = BikeProfile.getBikeProfile("road");
        
        // Unknown type should default to road
        Test.assertEqual(defaultProfile.dragCoefficient, roadProfile.dragCoefficient);
        
        logger.debug("Default profile uses road bike characteristics");
        
        return true;
    }
}

