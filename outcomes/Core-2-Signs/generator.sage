from sage.all import *
import math
from random import Random


class Generator(BaseGenerator):
    def data(self):
        rng = Random()

        quadrants = [
            {
                "roman": "I",
                "rad_low_num": 0,
                "rad_low_den": 1,
                "rad_high_num": 1,
                "rad_high_den": 2,
                "deg_low": 0,
                "deg_high": 90,
                "signs": {
                    "sin": "+",
                    "cos": "+",
                    "tan": "+",
                    "cot": "+",
                    "sec": "+",
                    "csc": "+",
                },
            },
            {
                "roman": "II",
                "rad_low_num": 1,
                "rad_low_den": 2,
                "rad_high_num": 1,
                "rad_high_den": 1,
                "deg_low": 90,
                "deg_high": 180,
                "signs": {
                    "sin": "+",
                    "cos": "-",
                    "tan": "-",
                    "cot": "-",
                    "sec": "-",
                    "csc": "+",
                },
            },
            {
                "roman": "III",
                "rad_low_num": 1,
                "rad_low_den": 1,
                "rad_high_num": 3,
                "rad_high_den": 2,
                "deg_low": 180,
                "deg_high": 270,
                "signs": {
                    "sin": "-",
                    "cos": "-",
                    "tan": "+",
                    "cot": "+",
                    "sec": "-",
                    "csc": "-",
                },
            },
            {
                "roman": "IV",
                "rad_low_num": 3,
                "rad_low_den": 2,
                "rad_high_num": 2,
                "rad_high_den": 1,
                "deg_low": 270,
                "deg_high": 360,
                "signs": {
                    "sin": "-",
                    "cos": "+",
                    "tan": "-",
                    "cot": "-",
                    "sec": "+",
                    "csc": "-",
                },
            },
        ]

        def format_pi_frac(num, den):
            if num == 0:
                return "0"
            pi_num = r"\pi" if abs(num) == 1 else rf"{abs(num)}\pi"
            sign = "-" if num < 0 else ""
            if den == 1:
                return rf"{sign}{pi_num}"
            return rf"{sign}\frac{{{pi_num}}}{{{den}}}"

        def format_bound_with_decimal(num, den):
            exact_tex = format_pi_frac(num, den)
            dec_val = float(Rational((num, den))) * math.pi
            return rf"{exact_tex}\ (\approx {dec_val:.2f})"

        axes_rad = [
            0.0,
            0.5 * math.pi,
            1.0 * math.pi,
            1.5 * math.pi,
            2.0 * math.pi,
        ]
        min_axis_dist = math.pi / 6.0

        trig_funcs = [
            ("sin", r"\sin\theta"),
            ("cos", r"\cos\theta"),
            ("tan", r"\tan\theta"),
            ("cot", r"\cot\theta"),
            ("sec", r"\sec\theta"),
            ("csc", r"\csc\theta"),
        ]

        chosen_funcs = rng.sample(trig_funcs, 4)

        def build_variation(func_item):
            q = rng.choice(quadrants)
            low_rat = Rational((q["rad_low_num"], q["rad_low_den"]))
            high_rat = Rational((q["rad_high_num"], q["rad_high_den"]))

            non_key_rad_candidates = []
            for k in range(5, 13):
                for p in range(1, 2 * k):
                    frac = Rational((p, k))
                    if frac <= low_rat or frac >= high_rat:
                        continue
                    if gcd(p, k) != 1:
                        continue
                    if (6 * frac) in ZZ or (4 * frac) in ZZ or (3 * frac) in ZZ:
                        continue
                    non_key_rad_candidates.append(frac)

            low_rad_float = float(low_rat) * math.pi
            high_rad_float = float(high_rat) * math.pi

            decimal_rad_candidates = []
            steps = 2000
            for i in range(1, steps):
                val = (2.0 * math.pi) * i / steps
                if val <= low_rad_float or val >= high_rad_float:
                    continue
                if all(abs(val - ax) >= min_axis_dist for ax in axes_rad):
                    rounded_val = round(val, 2)
                    if low_rad_float < rounded_val < high_rad_float and all(
                        abs(rounded_val - ax) >= min_axis_dist for ax in axes_rad
                    ):
                        decimal_rad_candidates.append(rounded_val)

            low_pi_tex = format_pi_frac(q["rad_low_num"], q["rad_low_den"])
            high_pi_tex = format_pi_frac(q["rad_high_num"], q["rad_high_den"])

            desc_type = rng.choice(["frac_pi", "decimal_rad", "inequality"])

            if desc_type == "frac_pi":
                frac = rng.choice(non_key_rad_candidates)
                angle_tex = format_pi_frac(frac.numerator(), frac.denominator())
                quad_desc_tex = rf"\theta = {angle_tex}"
                bound_explain_tex = rf"{low_pi_tex} &lt; {angle_tex} &lt; {high_pi_tex}"
            elif desc_type == "decimal_rad":
                dec_val = rng.choice(decimal_rad_candidates)
                dec_str = f"{dec_val:.2f}"
                low_both_tex = format_bound_with_decimal(q["rad_low_num"], q["rad_low_den"])
                high_both_tex = format_bound_with_decimal(q["rad_high_num"], q["rad_high_den"])
                quad_desc_tex = rf"\theta = {dec_str}"
                bound_explain_tex = rf"{low_both_tex} &lt; {dec_str} &lt; {high_both_tex}"
            else:
                if rng.choice(["radians", "degrees"]) == "radians":
                    quad_desc_tex = rf"{low_pi_tex} &lt; \theta &lt; {high_pi_tex}"
                    bound_explain_tex = quad_desc_tex
                else:
                    low_deg = rf"{q['deg_low']}^\circ"
                    high_deg = rf"{q['deg_high']}^\circ"
                    quad_desc_tex = rf"{low_deg} &lt; \theta &lt; {high_deg}"
                    bound_explain_tex = quad_desc_tex

            func_key, func_expr_tex = func_item
            sign_val = q["signs"][func_key]
            quad_roman = q["roman"]
            sign_word = "positive" if sign_val == "+" else "negative"

            return {
                "quad_desc_tex": quad_desc_tex,
                "func_expr_tex": func_expr_tex,
                "bound_explain_tex": bound_explain_tex,
                "quad_roman": quad_roman,
                "sign_val": sign_val,
                "sign_word": sign_word,
            }

        labels = ["a", "b", "c", "d"]
        variations = [build_variation(fn_item) for fn_item in chosen_funcs]

        prompt_lines = [
            "<p>For each given description of <m>\\theta</m>, identify the quadrant in which <m>\\theta</m> lies and determine the sign of the given trigonometric function.</p>"
        ]
        outtro_lines = ["<outtro>"]

        for lbl, var in zip(labels, variations):
            prompt_lines.append(
                f"<p><em>({lbl})</em> Given <m>{var['quad_desc_tex']}</m>, find the quadrant of <m>\\theta</m> and the sign of <m>{var['func_expr_tex']}</m>.</p>"
            )
            prompt_lines.append(
                f"<p><m>\\text{{Quadrant: }} \\underline{{\\hspace{{3cm}}}} \\quad \\text{{Sign of }} {var['func_expr_tex']}\\text{{: }} \\underline{{\\hspace{{3cm}}}}</m></p>"
            )
            outtro_lines.append(
                f"  <p><m>\\text{{({lbl}) }}\\quad {var['bound_explain_tex']} \\implies \\text{{Quadrant {var['quad_roman']}}}; \\quad {var['func_expr_tex']} \\text{{ is {var['sign_word']} ({var['sign_val']})}}</m></p>"
            )

        outtro_lines.append("</outtro>")

        return {
            "prompt_html": "\n".join(prompt_lines),
            "outtro": "\n".join(outtro_lines),
        }