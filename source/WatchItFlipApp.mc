import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

class WatchItFlipApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        Math.srand(System.getTimer());
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new WatchItFlipView();
        return [view, new WatchItFlipInput(view)];
    }
}

class WatchItFlipInput extends WatchUi.InputDelegate {
    private var _view as WatchItFlipView;

    function initialize(view as WatchItFlipView) {
        InputDelegate.initialize();
        _view = view;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var point = event.getCoordinates();
        if (!_view.isCoinAt(point[0], point[1])) {
            return false;
        }
        _view.flip();
        return true;
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        if (event.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        _view.flip();
        return true;
    }
}
