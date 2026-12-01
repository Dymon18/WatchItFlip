import Toybox.Attention;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class WatchItFlipView extends WatchUi.View {
    private const BACKGROUND = 0x101113;
    private const GOLD = 0xC6A56A;
    private const GOLD_HIGHLIGHT = 0xE4C98B;
    private const GOLD_SHADOW = 0x856C42;
    private const HEADS_COLOR = 0xF6C19A;
    private const TAILS_COLOR = 0xB9D7F5;
    private const SIGNATURE_COLOR = 0xBFC2BC;
    private const TEXT_COLOR = 0xF0F0EC;
    private const MUTED = 0x92969B;
    private const FRAME_MS = 40;
    private const EDGE_DEPTH = 8;
    private const CENTERED = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    private var _coin as CoinFlip;
    private var _timer as Timer.Timer;
    private var _heads as Graphics.BitmapType;
    private var _tails as Graphics.BitmapType;
    private var _labelFont as WatchUi.FontResource;
    private var _resultFont as WatchUi.FontResource;
    private var _signatureFont as WatchUi.FontResource;
    private var _title as String;
    private var _tapLabel as String;
    private var _headsLabel as String;
    private var _tailsLabel as String;
    private var _signature as String;

    private var _centerX as Number = 0;
    private var _centerY as Number = 0;
    private var _radius as Number = 0;
    private var _refreshAll as Boolean = true;

    function initialize() {
        View.initialize();
        _coin = new CoinFlip();
        _timer = new Timer.Timer();
        _heads = WatchUi.loadResource(Rez.Drawables.Heads) as Graphics.BitmapType;
        _tails = WatchUi.loadResource(Rez.Drawables.Tails) as Graphics.BitmapType;
        _labelFont = WatchUi.loadResource(Rez.Fonts.DisplayLabels) as WatchUi.FontResource;
        _resultFont = WatchUi.loadResource(Rez.Fonts.DisplayResult) as WatchUi.FontResource;
        _signatureFont = WatchUi.loadResource(Rez.Fonts.DisplaySignature) as WatchUi.FontResource;
        _title = (WatchUi.loadResource(Rez.Strings.AppName) as String).toUpper();
        _tapLabel = WatchUi.loadResource(Rez.Strings.TapLabel) as String;
        _headsLabel = WatchUi.loadResource(Rez.Strings.HeadsLabel) as String;
        _tailsLabel = WatchUi.loadResource(Rez.Strings.TailsLabel) as String;
        _signature = WatchUi.loadResource(Rez.Strings.Signature) as String;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _centerX = dc.getWidth() / 2;
        _centerY = dc.getHeight() * 47 / 100;
        _radius = dc.getWidth() / 3;
        _refreshAll = true;
    }

    function onShow() as Void {
        _refreshAll = true;
    }

    function onHide() as Void {
        if (_coin.isSpinning()) {
            _timer.stop();
            _coin.cancel();
        }
    }

    function isCoinAt(x as Number, y as Number) as Boolean {
        var dx = x - _centerX;
        var dy = y - _centerY;
        return _radius > 0 && dx * dx + dy * dy <= _radius * _radius;
    }

    function flip() as Void {
        if (_coin.start(System.getTimer())) {
            _refreshAll = true;
            _timer.start(method(:tick), FRAME_MS, true);
            WatchUi.requestUpdate();
        }
    }

    function tick() as Void {
        if (!_coin.isSpinning()) {
            return;
        }
        if (_coin.settle(System.getTimer())) {
            _timer.stop();
            _refreshAll = true;
            if (Attention has :vibrate && System.getDeviceSettings().vibrateOn) {
                Attention.vibrate([new Attention.VibeProfile(20, 45)]);
            }
        }
        WatchUi.requestUpdate();
    }

    private function drawCoin(dc as Graphics.Dc, face as Number, projection as Float) as Void {
        var scale = projection < 0 ? -projection : projection;
        var tilt = 1.0 - scale;
        var width = _radius * 2 - (tilt * 6.0).toNumber();
        var height = (scale * _radius * 2).toNumber();
        var left = _centerX - width / 2;
        var top = _centerY - height / 2;
        var depth = (tilt * EDGE_DEPTH).toNumber();

        if (depth > 0) {
            var edgeY = _centerY + depth / 2;
            var edgeHeight = height / 2 + depth / 2;
            dc.setAntiAlias(true);
            dc.setColor(GOLD_SHADOW, Graphics.COLOR_TRANSPARENT);
            dc.fillEllipse(_centerX, edgeY, width / 2, edgeHeight);
            if (height < 30) {
                dc.setColor(height < 12 ? GOLD_HIGHLIGHT : GOLD, Graphics.COLOR_TRANSPARENT);
                dc.fillEllipse(_centerX, edgeY + 1, width * 38 / 100, 1);
            }
        }

        if (height > 1) {
            dc.drawScaledBitmap(left, top, width, height, face == _coin.HEADS ? _heads : _tails);
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var spinning = _coin.isSpinning();
        dc.setColor(TEXT_COLOR, BACKGROUND);
        if (spinning && !_refreshAll) {
            var diameter = _radius * 2;
            dc.setClip(_centerX - _radius, _centerY - _radius, diameter, diameter + EDGE_DEPTH);
            dc.clear();
            dc.clearClip();
        } else {
            dc.clear();
            dc.setColor(SIGNATURE_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_centerX, dc.getHeight() * 92 / 100, _signatureFont, _signature, CENTERED);
            _refreshAll = false;
        }

        if (spinning) {
            var angle = _coin.angleInHalfTurns(System.getTimer());
            var side = (_coin.restingFace() + Math.floor(angle + 0.5).toNumber()) % 2;
            drawCoin(dc, side, Math.cos(Math.PI * angle).toFloat());
            return;
        }

        var face = _coin.restingFace();
        var labelY = dc.getHeight() * 85 / 100;
        drawCoin(dc, face, 1.0);
        if (_coin.hasResult()) {
            var heads = face == _coin.HEADS;
            dc.setColor(heads ? HEADS_COLOR : TAILS_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_centerX, labelY, _resultFont, heads ? _headsLabel : _tailsLabel, CENTERED);
        } else {
            dc.setColor(TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_centerX, dc.getHeight() * 9 / 100, _labelFont, _title, CENTERED);
            dc.setColor(MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_centerX, labelY, _labelFont, _tapLabel, CENTERED);
        }
    }
}
