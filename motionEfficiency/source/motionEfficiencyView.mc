import Toybox.Activity;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

class motionEfficiencyView extends WatchUi.SimpleDataField {
    const displayUnitMap = {
            0 => Rez.Strings.displayUnits0,
            1 => Rez.Strings.displayUnits1,
            2 => Rez.Strings.displayUnits2
    };

    // Settings
    var avgMode as Number;
    var displayUnits as Number;

    // Rolling Averages
    var rollingHR as RollingAverage;
    var rollingPower as RollingAverage;
    var rollingSpeed as RollingAverage;

    function initialize() {
        SimpleDataField.initialize();

        avgMode = Application.Properties.getValue("avgMode") as Number;
        displayUnits = Application.Properties.getValue("displayUnits") as Number;
        label = WatchUi.loadResource(displayUnitMap[displayUnits]) as String;

        rollingHR = new RollingAverage();
        rollingPower = new RollingAverage();
        rollingSpeed = new RollingAverage();
    }

    function compute(info as Activity.Info) as Numeric or Duration or String or Null {

        if (info.currentHeartRate != null and info.currentPower != null and info.currentSpeed != null) {
            rollingHR.add(info.currentHeartRate);
            rollingPower.add(info.currentPower);
            rollingSpeed.add(info.currentSpeed);
        }

        var avgHR = rollingHR.getAverage(avgMode);
        var avgPower = rollingPower.getAverage(avgMode);
        var avgSpeed = rollingSpeed.getAverage(avgMode);

        if (avgHR > 0 and avgSpeed > 0) {

            var motionEfficiency = avgPower / (avgSpeed * avgHR / 60);  // watts per meter per heartbeat
            var aeroEfficiency = avgPower / avgSpeed;  // watts per meter per second
            var powerEfficiency = avgPower / (avgHR / 60);  // watts per hearbeats per second

            switch (displayUnits) {
                case 0:
                    return motionEfficiency.format("%d");
                case 1:
                    return aeroEfficiency.format("%d");
                case 2:
                    return powerEfficiency.format("%d");
                default:
                    break;
            }

        }
        return "--";
    }
}