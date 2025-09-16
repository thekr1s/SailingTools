//!
//! Copyright 2017-2018 by Dan Perik
//!

using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.System as Sys;
using Toybox.Lang as Lang;
using Toybox.Position as Position;
using Toybox.Time as Time;
using Toybox.Time.Gregorian as Gregorian;
using Toybox.Timer as Timer;
using Toybox.ActivityRecording as Record;
using Toybox.Application as App;

class SailingToolsTrackView extends Ui.View {
    var speedLog = [];
    var size = 100;
    var first = 0;
    var updated = false;
    var speedText = null;
    var bearingArrow = null; // BearingArrow object
    var posnInfo = null;

    
    function initialize() {
        View.initialize();
        for (var i = 0; i < size; i++) {
            speedLog.add(0.1);
        }
		self.bearingArrow = new BearingArrow();
		self.bearingArrow.setColors( Gfx.COLOR_LT_GRAY, Gfx.COLOR_DK_GREEN );
    }
    
    function onLayout( dc ) {
        onUpdate( dc ); // Need to do the initial update of dynamic content
    }
	
	// Handle Select button press
	function doSelect() {
		// push context menu
        return true;
	}
    function setPosition(info, lastUpdate) {
        var myLocation = info.position.toDegrees();
        posnInfo = info;
        var speed = info.speed * 1.94384;
        System.println(speed + " knt; Lat, lon: " + myLocation[0] + " " + myLocation[1] + " " + lastUpdate);
        speedLog[first] = speed;
        first += 1;
        first %= size;
        updated = true;		
    }


    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() {
        System.println("Show trackView");
    }

    // Update the view
    function onUpdate(dc) {
        System.println("trackView update");
        if (updated) {
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_WHITE);
            dc.clear();
            dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_WHITE);
            for (var i = 0; i < 25; i += 5) {
                dc.fillRectangle(10, dc.getHeight() - 50 -  i * 5, 220, 2);
            }
            var s;
            // dc.fillCircle(100,100,50);		
            for (var i = 0; i < size; i++) {
                var idx=(first+i)% size;
                s = speedLog[idx];
                var c;
                if (s > 17.5) {c = Gfx.COLOR_RED;}
                else  if (s >15 ) {c = Gfx.COLOR_ORANGE;}
                else  if (s >12.5 ) {c = 0xFFFF00;}
                else  if (s >10 ) {c = Gfx.COLOR_GREEN;}
                else  if (s >7.5 ) {c = Gfx.COLOR_DK_GREEN;}
                else  if (s >5 ) {c = Gfx.COLOR_BLUE;}
                else {c = Gfx.COLOR_DK_BLUE;}
                dc.setColor(c, Gfx.COLOR_TRANSPARENT);
                // Sys.println(i + " " + s);
                dc.fillRectangle(i*2+ 20, dc.getHeight() - 50 -  s * 5, 2, s * 5);
            }
            updated = false;
            dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_TRANSPARENT);

            dc.drawText(dc.getWidth() / 2,
                75,
                Graphics.FONT_NUMBER_THAI_HOT,
                s.format("%2.1f"),
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
            s = today.hour.format("%2d") + ":" + today.min.format("%02d") + ":" + today.sec.format("%02d");

            dc.drawText(dc.getWidth() / 2,
                8,
                Graphics.FONT_LARGE,
                s,
                Graphics.TEXT_JUSTIFY_CENTER);
            if (posnInfo) {
                var heading_deg = posnInfo.heading * (180 / Math.PI);
                if (heading_deg < 0) { heading_deg += 360; } // make sure degrees are positive
                self.bearingArrow.draw( dc, heading_deg );
            }
            // camControl.drawStatus(dc);
        }

    }

}
