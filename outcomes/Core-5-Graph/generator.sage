from sage.all import *
import random


class Generator(BaseGenerator):
    def data(self):
        trig_configs = [
            {
                "name": "sine",
                "symbol": r"\sin",
                "image": "assets/sine.png",
                "features": [
                    r"\text{Period: } 2\pi \text{ (graphed on } [0, 2\pi]\text{)}",
                    r"\text{Amplitude: } 1 \text{ (maximum } y = 1 \text{ at } x = \frac{\pi}{2}\text{, minimum } y = -1 \text{ at } x = \frac{3\pi}{2}\text{)}",
                    r"x\text{-intercepts: } (0, 0), \left(\pi, 0\right), \left(2\pi, 0\right)",
                    r"y\text{-intercept: } (0, 0)",
                    r"\text{Smooth sinusoidal curve passing through all five key points with labeled axes}",
                ],
            },
            {
                "name": "cosine",
                "symbol": r"\cos",
                "image": "assets/cosine.png",
                "features": [
                    r"\text{Period: } 2\pi \text{ (graphed on } [0, 2\pi]\text{)}",
                    r"\text{Amplitude: } 1 \text{ (maximums } y = 1 \text{ at } x = 0, 2\pi\text{; minimum } y = -1 \text{ at } x = \pi\text{)}",
                    r"x\text{-intercepts: } \left(\frac{\pi}{2}, 0\right), \left(\frac{3\pi}{2}, 0\right)",
                    r"y\text{-intercept: } (0, 1)",
                    r"\text{Smooth sinusoidal curve passing through all five key points with labeled axes}",
                ],
            },
            {
                "name": "tangent",
                "symbol": r"\tan",
                "image": "assets/tangent.png",
                "features": [
                    r"\text{Period: } \pi \text{ (graphed on } \left(-\frac{\pi}{2}, \frac{\pi}{2}\right)\text{)}",
                    r"\text{Vertical asymptotes: } x = -\frac{\pi}{2} \text{ and } x = \frac{\pi}{2}",
                    r"x\text{-intercept and } y\text{-intercept: } (0, 0)",
                    r"\text{Quarter-period guide points: } \left(-\frac{\pi}{4}, -1\right) \text{ and } \left(\frac{\pi}{4}, 1\right)",
                    r"\text{Increasing curve approaching the vertical asymptotes with labeled axes}",
                ],
            },
            {
                "name": "cotangent",
                "symbol": r"\cot",
                "image": "assets/cotangent.png",
                "features": [
                    r"\text{Period: } \pi \text{ (graphed on } (0, \pi)\text{)}",
                    r"\text{Vertical asymptotes: } x = 0 \text{ and } x = \pi",
                    r"x\text{-intercept: } \left(\frac{\pi}{2}, 0\right) \text{ (no } y\text{-intercept)}",
                    r"\text{Quarter-period guide points: } \left(\frac{\pi}{4}, 1\right) \text{ and } \left(\frac{3\pi}{4}, -1\right)",
                    r"\text{Decreasing curve approaching the vertical asymptotes with labeled axes}",
                ],
            },
            {
                "name": "secant",
                "symbol": r"\sec",
                "image": "assets/secant.png",
                "features": [
                    r"\text{Period: } 2\pi \text{ (graphed on } [0, 2\pi]\text{)}",
                    r"\text{Vertical asymptotes: } x = \frac{\pi}{2} \text{ and } x = \frac{3\pi}{2}",
                    r"\text{Local minimums: } (0, 1) \text{ and } (2\pi, 1)\text{; local maximum: } (\pi, -1)",
                    r"\text{Range: } (-\infty, -1] \cup [1, \infty) \text{ (no } x\text{-intercepts; } y\text{-intercept at } (0, 1)\text{)}",
                    r"\text{U-shaped branches opening away from } y = 0 \text{ toward the vertical asymptotes}",
                ],
            },
            {
                "name": "cosecant",
                "symbol": r"\csc",
                "image": "assets/cosecant.png",
                "features": [
                    r"\text{Period: } 2\pi \text{ (graphed on } (0, 2\pi)\text{)}",
                    r"\text{Vertical asymptotes: } x = 0, x = \pi, \text{ and } x = 2\pi",
                    r"\text{Local minimum: } \left(\frac{\pi}{2}, 1\right)\text{; local maximum: } \left(\frac{3\pi}{2}, -1\right)",
                    r"\text{Range: } (-\infty, -1] \cup [1, \infty) \text{ (no } x\text{-intercepts and no } y\text{-intercept)}",
                    r"\text{U-shaped branches opening away from } y = 0 \text{ toward the vertical asymptotes}",
                ],
            },
        ]

        chosen = random.choice(trig_configs)

        outtro_lines = [
            "<outtro>",
            rf'    <p><image source="{chosen["image"]}"/></p>',
            "    <list>",
        ]
        for feat in chosen["features"]:
            outtro_lines.append(rf"        <item><p><m>{feat}</m></p></item>")
        outtro_lines.append("    </list>")
        outtro_lines.append("</outtro>")

        return {
            "func_name": chosen["name"],
            "func_symbol": chosen["symbol"],
            "outtro": "\n".join(outtro_lines),
        }