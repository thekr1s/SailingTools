using BLEBarrel;
using Toybox.Graphics as Gfx;
using Toybox.System as Sys;

var mMessage = "Starting Widget";

class CamControl {
  var recording = false;
	var bleDevice;
  var scanTimer = null;
  var scanning_started=false;

  function init() {
    bleDevice = new BLEBarrel.BleDevice();
    BluetoothLowEnergy.setDelegate(bleDevice);
    scanTimer = new Timer.Timer();
    startScanning();
  }

  function scanTimeout() as Void{
    if (bleDevice.scanning) {
      scanning_started=false;
      bleDevice.close();
      Sys.println("scanTimeout close bleDevice");
    }
  }

  function startScanning(){
    // Connect to camera
    scanning_started=true;
    bleDevice.open();
    bleDevice.currentMode = BLEBarrel.cmdSet4k30;
    scanTimer.start(method(:scanTimeout), 20000, false);
  }

  function stop(){
    stopRec();
    bleDevice.close();
  }

  function toggleRec(){
    if (!scanning_started) {
      startScanning();
    } else if (recording) {
      stopRec();
    } else {
      startRec();
    }
  }
  function startRec(){
    if (bleDevice.scanning) {
      // Don't start
      return;
    }
    bleDevice.sendCMD(bleDevice.currentMode);
    bleDevice.sendCMD(bleDevice.cmdApply);
    bleDevice.recState = BLEBarrel.stateStarting;
    bleDevice.sendCMD(BLEBarrel.cmdStartRec);
    Sys.println("startRec");
    mMessage = "Starting...";
    recording=true;
  }

  function stopRec(){
    bleDevice.recState = BLEBarrel.stateStopping;
    bleDevice.sendCMD(BLEBarrel.cmdStopRec);      
    Sys.println("stopRec");
    mMessage = "Stopping...";
    recording=false;
  }

  function newPosition(info) {
      // The X3 does not seem to do anything with the position. Save the energy
      // bleDevice.sendPosition(info);
  }

	function getCamStateStr(){
    if (!scanning_started) {
			return "Idle";
    } else	if (bleDevice.scanning){
			return "Scanning....";
		} else { 
			switch (bleDevice.recState ){
			case 0:
				return "Stopped";
			case 1:
				return "Recording";
			case 2:
				return "Starting....";
			case 3:
				return "Stopping....";
			default:
				return "Unknown....";
			}
		}

	}

    function drawStatus(dc as Gfx.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var color=null;
        if (!scanning_started) {
          color=Gfx.COLOR_DK_GRAY;
        } else if (bleDevice.scanning) {
          color=Gfx.COLOR_DK_RED;
        } else if (recording) {
          color=Gfx.COLOR_DK_GREEN;
        } else {
          color=Gfx.COLOR_DK_GREEN;
        }
        dc.setColor(color, Gfx.COLOR_TRANSPARENT);
        // dc.drawText(w/2, h-60, Graphics.FONT_TINY, mMessage, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(w/2, h-40, Graphics.FONT_TINY, getCamStateStr(), Graphics.TEXT_JUSTIFY_CENTER);
        // dc.setPenWidth(6);
        // dc.drawEllipse(w/2, h/2, w/2-2, h/2-2);
    }
}