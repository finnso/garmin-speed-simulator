using Toybox.Test;
using Toybox.Lang;

(:test)
class RiderProfileTest {
    
    // Test total mass calculation
    (:test)
    function testTotalMass(logger) {
        var bikeProfile = BikeProfile.getBikeProfile("road");
        var wheelsetFactor = BikeProfile.getWheelsetFactor("medium");
        
        var riderProfile = new RiderProfile(75.0, 175.0, 8.0, bikeProfile, wheelsetFactor);
        
        var totalMass = riderProfile.getTotalMass();
        
        // Should be rider weight + bike weight
        Test.assertEqual(totalMass, 83.0);
        
        logger.debug("Total mass: " + totalMass + " kg");
        
        return true;
    }
    
    // Test frontal area calculation
    (:test)
    function testFrontalArea(logger) {
        var bikeProfile = BikeProfile.getBikeProfile("road");
        var wheelsetFactor = BikeProfile.getWheelsetFactor("medium");
        
        var riderProfile = new RiderProfile(75.0, 175.0, 8.0, bikeProfile, wheelsetFactor);
        
        var frontalArea = riderProfile.getFrontalArea();
        
        // Frontal area should be positive and reasonable (0.3-0.5 m² for cycling)
        Test.assert(frontalArea > 0.3);
        Test.assert(frontalArea < 0.5);
        
        logger.debug("Frontal area: " + frontalArea + " m²");
        
        return true;
    }
    
    // Test frontal area varies with bike type
    (:test)
    function testFrontalAreaByBikeType(logger) {
        var roadProfile = BikeProfile.getBikeProfile("road");
        var ttProfile = BikeProfile.getBikeProfile("tt");
        var wheelsetFactor = BikeProfile.getWheelsetFactor("medium");
        
        var riderRoad = new RiderProfile(75.0, 175.0, 8.0, roadProfile, wheelsetFactor);
        var riderTT = new RiderProfile(75.0, 175.0, 8.0, ttProfile, wheelsetFactor);
        
        var areaRoad = riderRoad.getFrontalArea();
        var areaTT = riderTT.getFrontalArea();
        
        // TT position should have smaller frontal area
        Test.assert(areaTT < areaRoad);
        
        logger.debug("Road frontal area: " + areaRoad + " m²");
        logger.debug("TT frontal area: " + areaTT + " m²");
        
        return true;
    }
    
    // Test cached values are returned
    (:test)
    function testCachedValues(logger) {
        var bikeProfile = BikeProfile.getBikeProfile("road");
        var wheelsetFactor = BikeProfile.getWheelsetFactor("medium");
        
        var riderProfile = new RiderProfile(75.0, 175.0, 8.0, bikeProfile, wheelsetFactor);
        
        // Get values multiple times - should return same cached values
        var mass1 = riderProfile.getTotalMass();
        var mass2 = riderProfile.getTotalMass();
        var area1 = riderProfile.getFrontalArea();
        var area2 = riderProfile.getFrontalArea();
        
        Test.assertEqual(mass1, mass2);
        Test.assertEqual(area1, area2);
        
        logger.debug("Cached values returned correctly");
        
        return true;
    }
}

