import Toybox.Lang;
import Toybox.Math;

class CoinFlip {
    const HEADS = 0;
    const TAILS = 1;
    private const DURATION_MS = 4000;

    private var _startedAt as Number? = null;
    private var _target as Number = HEADS;
    private var _result as Number? = null;
    private var _halfTurns as Number = 8;

    function isSpinning() as Boolean {
        return _startedAt != null;
    }

    function hasResult() as Boolean {
        return _result != null;
    }

    function restingFace() as Number {
        return _result == TAILS ? TAILS : HEADS;
    }

    function start(now as Number) as Boolean {
        if (isSpinning()) {
            return false;
        }

        // Use a higher random bit so patterns in the generator's low bit do not drive results.
        _target = (Math.rand() >> 8) & 1;
        _halfTurns = restingFace() == _target ? 8 : 9;
        _startedAt = now;
        return true;
    }

    function settle(now as Number) as Boolean {
        var startTime = _startedAt;
        if (startTime == null || now - startTime < DURATION_MS) {
            return false;
        }

        _result = _target;
        cancel();
        return true;
    }

    function cancel() as Void {
        _startedAt = null;
    }

    function angleInHalfTurns(now as Number) as Float {
        var startTime = _startedAt;
        if (startTime == null) {
            return 0.0;
        }

        var elapsed = now - startTime;
        var remaining = elapsed < DURATION_MS ? DURATION_MS - elapsed : 0;
        var fraction = remaining.toFloat() / DURATION_MS;
        // A quadratic ease-out gives the last half-turn the most time.
        return (1.0 - fraction * fraction) * _halfTurns;
    }
}
