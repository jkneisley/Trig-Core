from sage.all import *
import math
from random import Random


class Generator(BaseGenerator):
    WORD_BANK = [
        "hinkus",
        "blob",
        "bleeb",
        "squid",
        "sulter",
        "splazy",
        "skulk",
        "queue",
        "boop",
        "moop",
        "zappy",
        "zonk",
        "jinx",
        "quack",
        "fuzz",
        "fizz",
        "womp",
        "kooky",
        "yak",
        "jib",
        "wig",
        "wax",
        "zap",
        "zest",
        "bop",
        "bonk",
        "dork",
        "flub",
        "glop",
        "klutz",
        "moxie",
        "puck",
        "quilt",
        "snark",
        "twirp",
        "vibe",
        "wacky",
        "yodel",
        "zesty",
        "bloop",
        "clunk",
        "dweeb",
        "fluff",
        "goof",
        "huff",
        "jiffy",
        "knack",
        "loopy",
        "mush",
        "noodle",
        "ooze",
        "peep",
        "quirk",
        "ruff",
        "snazzy",
        "twerp",
        "woof",
        "yeet",
        "zill",
    ]

    @staticmethod
    def _format_pi_frac(num, den):
        if num == 0:
            return "0"
        pi_num = r"\pi" if abs(num) == 1 else rf"{abs(num)}\pi"
        sign = "-" if num < 0 else ""
        if den == 1:
            return rf"{sign}{pi_num}"
        return rf"{sign}\frac{{{pi_num}}}{{{den}}}"

    @classmethod
    def _format_bound_with_decimal(cls, num, den):
        exact_tex = cls._format_pi_frac(num, den)
        dec_val = float(Rational((num, den))) * math.pi
        return rf"{exact_tex}\ (\approx {dec_val:.2f})"

    def _build_core2(self, rng):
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

            low_pi_tex = self._format_pi_frac(q["rad_low_num"], q["rad_low_den"])
            high_pi_tex = self._format_pi_frac(q["rad_high_num"], q["rad_high_den"])

            desc_type = rng.choice(["frac_pi", "decimal_rad", "inequality"])
            if desc_type == "frac_pi":
                frac = rng.choice(non_key_rad_candidates)
                angle_tex = self._format_pi_frac(frac.numerator(), frac.denominator())
                quad_desc_tex = rf"\theta = {angle_tex}"
                bound_explain_tex = rf"{low_pi_tex} &lt; {angle_tex} &lt; {high_pi_tex}"
            elif desc_type == "decimal_rad":
                dec_val = rng.choice(decimal_rad_candidates)
                dec_str = f"{dec_val:.2f}"
                low_both_tex = self._format_bound_with_decimal(
                    q["rad_low_num"], q["rad_low_den"]
                )
                high_both_tex = self._format_bound_with_decimal(
                    q["rad_high_num"], q["rad_high_den"]
                )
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
        return "\n".join(prompt_lines), "\n".join(outtro_lines)

    def _build_core4(self, rng):
        base_angles = set()
        for k in range(-12, 25):
            if k != 0:
                base_angles.add(30 * k)
        for k in range(-8, 17):
            if k != 0:
                base_angles.add(45 * k)

        angle_pool = sorted(base_angles)
        chosen_degs = rng.sample(angle_pool, 4)

        num_deg_to_rad = rng.choice([1, 2, 3])
        directions = ["deg_to_rad"] * num_deg_to_rad + ["rad_to_deg"] * (
            4 - num_deg_to_rad
        )
        rng.shuffle(directions)

        labels = ["a", "b", "c", "d"]
        prompt_lines = [
            "<p>Convert each angle measure from degrees to radians or from radians to degrees, as appropriate. Give exact answers.</p>"
        ]
        outtro_lines = ["<outtro>"]

        for lbl, deg_val, direction in zip(labels, chosen_degs, directions):
            rad_rat = Rational((deg_val, 180))
            rad_tex = self._format_pi_frac(rad_rat.numerator(), rad_rat.denominator())
            deg_tex = rf"{deg_val}^\circ"

            if direction == "deg_to_rad":
                prompt_lines.append(
                    f"<p><em>({lbl})</em> <m>{deg_tex} = \\underline{{\\hspace{{3.5cm}}}}</m></p>"
                )
                outtro_lines.append(
                    f"  <p><m>\\text{{({lbl}) }}\\quad {deg_tex} \\cdot \\frac{{\\pi}}{{180^\\circ}} = {rad_tex}</m></p>"
                )
            else:
                prompt_lines.append(
                    f"<p><em>({lbl})</em> <m>{rad_tex} = \\underline{{\\hspace{{3.5cm}}}}</m></p>"
                )
                outtro_lines.append(
                    f"  <p><m>\\text{{({lbl}) }}\\quad {rad_tex} \\cdot \\frac{{180^\\circ}}{{\\pi}} = {deg_tex}</m></p>"
                )

        outtro_lines.append("</outtro>")
        return "\n".join(prompt_lines), "\n".join(outtro_lines)

    def _build_core6(self, rng):
        angle_vars = [r"\theta", r"\alpha", r"\beta", "x"]
        ang = rng.choice(angle_vars)

        item_pool = [
            (
                "reciprocal",
                rf"\sin({ang}) \cdot \csc({ang})",
                [
                    (rf"\sin({ang}) \cdot \csc({ang})", r"\text{Given}"),
                    (
                        rf"\sin({ang}) \cdot \frac{{1}}{{\sin({ang})}}",
                        r"\text{Reciprocal identity: }\csc(u)=\frac{1}{\sin(u)}",
                    ),
                    (r"1", r"\text{Simplify product}"),
                ],
            ),
            (
                "reciprocal",
                rf"\cos({ang}) \cdot \sec({ang})",
                [
                    (rf"\cos({ang}) \cdot \sec({ang})", r"\text{Given}"),
                    (
                        rf"\cos({ang}) \cdot \frac{{1}}{{\cos({ang})}}",
                        r"\text{Reciprocal identity: }\sec(u)=\frac{1}{\cos(u)}",
                    ),
                    (r"1", r"\text{Simplify product}"),
                ],
            ),
            (
                "reciprocal",
                rf"\tan({ang}) \cdot \cot({ang})",
                [
                    (rf"\tan({ang}) \cdot \cot({ang})", r"\text{Given}"),
                    (
                        rf"\tan({ang}) \cdot \frac{{1}}{{\tan({ang})}}",
                        r"\text{Reciprocal identity: }\cot(u)=\frac{1}{\tan(u)}",
                    ),
                    (r"1", r"\text{Simplify product}"),
                ],
            ),
            (
                "quotient",
                rf"\frac{{\sin({ang})}}{{\cos({ang})}}",
                [
                    (rf"\frac{{\sin({ang})}}{{\cos({ang})}}", r"\text{Given}"),
                    (
                        rf"\tan({ang})",
                        r"\text{Quotient identity: }\frac{\sin(u)}{\cos(u)}=\tan(u)",
                    ),
                ],
            ),
            (
                "quotient",
                rf"\frac{{\cos({ang})}}{{\sin({ang})}}",
                [
                    (rf"\frac{{\cos({ang})}}{{\sin({ang})}}", r"\text{Given}"),
                    (
                        rf"\cot({ang})",
                        r"\text{Quotient identity: }\frac{\cos(u)}{\sin(u)}=\cot(u)",
                    ),
                ],
            ),
            (
                "quotient",
                rf"\sin({ang}) \cdot \cot({ang})",
                [
                    (rf"\sin({ang}) \cdot \cot({ang})", r"\text{Given}"),
                    (
                        rf"\sin({ang}) \cdot \frac{{\cos({ang})}}{{\sin({ang})}}",
                        r"\text{Quotient identity: }\cot(u)=\frac{\cos(u)}{\sin(u)}",
                    ),
                    (rf"\cos({ang})", r"\text{Simplify product}"),
                ],
            ),
            (
                "quotient",
                rf"\cos({ang}) \cdot \tan({ang})",
                [
                    (rf"\cos({ang}) \cdot \tan({ang})", r"\text{Given}"),
                    (
                        rf"\cos({ang}) \cdot \frac{{\sin({ang})}}{{\cos({ang})}}",
                        r"\text{Quotient identity: }\tan(u)=\frac{\sin(u)}{\cos(u)}",
                    ),
                    (rf"\sin({ang})", r"\text{Simplify product}"),
                ],
            ),
            (
                "pythagorean",
                rf"1 - \cos^2({ang})",
                [
                    (rf"1 - \cos^2({ang})", r"\text{Given}"),
                    (
                        rf"\sin^2({ang})",
                        r"\text{Pythagorean identity: }\sin^2(u)+\cos^2(u)=1",
                    ),
                ],
            ),
            (
                "pythagorean",
                rf"1 - \sin^2({ang})",
                [
                    (rf"1 - \sin^2({ang})", r"\text{Given}"),
                    (
                        rf"\cos^2({ang})",
                        r"\text{Pythagorean identity: }\sin^2(u)+\cos^2(u)=1",
                    ),
                ],
            ),
            (
                "pythagorean",
                rf"\sec^2({ang}) - \tan^2({ang})",
                [
                    (rf"\sec^2({ang}) - \tan^2({ang})", r"\text{Given}"),
                    (
                        r"1",
                        r"\text{Pythagorean identity: }1+\tan^2(u)=\sec^2(u)",
                    ),
                ],
            ),
            (
                "pythagorean",
                rf"\csc^2({ang}) - \cot^2({ang})",
                [
                    (rf"\csc^2({ang}) - \cot^2({ang})", r"\text{Given}"),
                    (
                        r"1",
                        r"\text{Pythagorean identity: }1+\cot^2(u)=\csc^2(u)",
                    ),
                ],
            ),
            (
                "even_odd",
                rf"\frac{{\sin(-{ang})}}{{\cos(-{ang})}}",
                [
                    (rf"\frac{{\sin(-{ang})}}{{\cos(-{ang})}}", r"\text{Given}"),
                    (
                        rf"\frac{{-\sin({ang})}}{{\cos({ang})}}",
                        r"\text{Even-odd identities: }\sin(-u)=-\sin(u)\text{ and }\cos(-u)=\cos(u)",
                    ),
                    (
                        rf"-\tan({ang})",
                        r"\text{Quotient identity: }\frac{\sin(u)}{\cos(u)}=\tan(u)",
                    ),
                ],
            ),
            (
                "even_odd",
                rf"\cos(-{ang}) \cdot \sec({ang})",
                [
                    (rf"\cos(-{ang}) \cdot \sec({ang})", r"\text{Given}"),
                    (
                        rf"\cos({ang}) \cdot \frac{{1}}{{\cos({ang})}}",
                        r"\text{Even identity }\cos(-u)=\cos(u)\text{ and reciprocal }\sec(u)=\frac{1}{\cos(u)}",
                    ),
                    (r"1", r"\text{Simplify product}"),
                ],
            ),
            (
                "even_odd",
                rf"\sin(-{ang}) \cdot \csc({ang})",
                [
                    (rf"\sin(-{ang}) \cdot \csc({ang})", r"\text{Given}"),
                    (
                        rf"-\sin({ang}) \cdot \frac{{1}}{{\sin({ang})}}",
                        r"\text{Odd identity }\sin(-u)=-\sin(u)\text{ and reciprocal }\csc(u)=\frac{1}{\sin(u)}",
                    ),
                    (r"-1", r"\text{Simplify product}"),
                ],
            ),
        ]

        categories = ["reciprocal", "quotient", "pythagorean", "even_odd"]
        c1, c2 = rng.sample(categories, 2)
        first_item = rng.choice([it for it in item_pool if it[0] == c1])
        second_item = rng.choice([it for it in item_pool if it[0] == c2])
        chosen = [first_item, second_item]
        rng.shuffle(chosen)

        prompt_lines = [
            "<p>Use fundamental trigonometric identities to simplify each expression. An expression is simplified when it is written as a single trigonometric expression or a numeric value, contains no quotients or products that can be combined by an identity, and has no negative signs inside the angle argument.</p>"
        ]
        outtro_lines = ["<outtro>"]

        labels = ["a", "b"]
        for lbl, (_, expr_tex, rows) in zip(labels, chosen):
            prompt_lines.append(
                f"<p><em>({lbl})</em> <m>{expr_tex} = \\underline{{\\hspace{{4cm}}}}</m></p>"
            )
            outtro_lines.append(f"  <p><em>({lbl})</em></p>")
            for expr_step, reason_tex in rows:
                outtro_lines.append(
                    f"  <p><m>{expr_step} \\quad | \\quad {reason_tex}</m></p>"
                )

        outtro_lines.append("</outtro>")
        return "\n".join(prompt_lines), "\n".join(outtro_lines)

    def _build_core10(self, rng):
        unique_words = list(dict.fromkeys(self.WORD_BANK))
        short_funny_words = [w for w in unique_words if len(w) <= 6]
        w1, w2, w3, w4 = rng.sample(short_funny_words, 4)

        frac_12 = rf"\dfrac{{{w1}}}{{{w2}}}"
        frac_34 = rf"\dfrac{{{w3}}}{{{w4}}}"

        functions = [
            (r"\sin", False, "sin"),
            (r"\cos", False, "cos"),
            (r"\tan", False, "tan"),
            (r"\cot", False, "cot"),
            (r"\sec", False, "sec"),
            (r"\csc", False, "csc"),
            (r"\arcsin", True, "sin"),
            (r"\arccos", True, "cos"),
            (r"\arctan", True, "tan"),
            (r"\operatorname{arccot}", True, "cot"),
            (r"\operatorname{arcsec}", True, "sec"),
            (r"\operatorname{arccsc}", True, "csc"),
        ]

        func_tex, is_inverse, base_trig = rng.choice(functions)

        if is_inverse:
            expr_side = rf"{func_tex}\left({frac_12}\right)"
            other_side = frac_34
            angle_tex = frac_34
            ratio_tex = frac_12
        else:
            expr_side = rf"{func_tex}\left({frac_34}\right)"
            other_side = frac_12
            angle_tex = frac_34
            ratio_tex = frac_12

        if rng.choice([True, False]):
            statement_tex = rf"{expr_side} = {other_side}"
        else:
            statement_tex = rf"{other_side} = {expr_side}"

        def pythag_radical(first_term, second_term, sum_of_squares):
            if sum_of_squares:
                return rf"\sqrt{{{first_term}^2 + {second_term}^2}}"
            return rf"\sqrt{{{first_term}^2 - {second_term}^2}}"

        trig_specs = {
            "sin": {
                "tri": ("opposite", "hypotenuse", "adjacent", False, w2, w1),
                "coord": ("y", "r", "x", False, w2, w1),
            },
            "cos": {
                "tri": ("adjacent", "hypotenuse", "opposite", False, w2, w1),
                "coord": ("x", "r", "y", False, w2, w1),
            },
            "tan": {
                "tri": ("opposite", "adjacent", "hypotenuse", True, w1, w2),
                "coord": ("y", "x", "r", True, w1, w2),
            },
            "cot": {
                "tri": ("adjacent", "opposite", "hypotenuse", True, w1, w2),
                "coord": ("x", "y", "r", True, w1, w2),
            },
            "sec": {
                "tri": ("hypotenuse", "adjacent", "opposite", False, w1, w2),
                "coord": ("r", "x", "y", False, w1, w2),
            },
            "csc": {
                "tri": ("hypotenuse", "opposite", "adjacent", False, w1, w2),
                "coord": ("r", "y", "x", False, w1, w2),
            },
        }

        mode = rng.choice(["triangle", "coordinate"])

        if mode == "triangle":
            num_key, den_key, miss_key, is_hyp, t1, t2 = trig_specs[base_trig]["tri"]
            tri_vals = {
                num_key: w1,
                den_key: w2,
                miss_key: pythag_radical(t1, t2, is_hyp),
            }
            items = [
                (r"\text{The side adjacent: }", tri_vals["adjacent"]),
                (r"\text{The angle: }", angle_tex),
                (r"\text{The side opposite: }", tri_vals["opposite"]),
                (r"\text{The hypotenuse: }", tri_vals["hypotenuse"]),
                (r"\text{The ratio of sides: }", ratio_tex),
            ]
        else:
            num_key, den_key, miss_key, is_r, t1, t2 = trig_specs[base_trig]["coord"]
            coord_vals = {
                num_key: w1,
                den_key: w2,
                miss_key: pythag_radical(t1, t2, is_r),
            }
            items = [
                (r"\text{The angle: }", angle_tex),
                (r"\text{The ratio: }", ratio_tex),
                (r"y\text{: }", coord_vals["y"]),
                (r"x\text{: }", coord_vals["x"]),
                (r"r\text{: }", coord_vals["r"]),
            ]

        rng.shuffle(items)

        prompt_lines = [
            f"<p>Identify each of the following from the equation: "
            f"<m>{statement_tex}</m>. Use the Pythagorean theorem to express any "
            f"value not directly given in the ratio.</p>"
        ]
        outtro_lines = ["<outtro>"]

        for label_tex, val_tex in items:
            prompt_lines.append(
                f"<p><m>{label_tex} \\underline{{\\hspace{{4cm}}}}</m></p>"
            )
            outtro_lines.append(f"  <p><m>{label_tex}{val_tex}</m></p>")

        outtro_lines.append("</outtro>")
        return "\n".join(prompt_lines), "\n".join(outtro_lines)

    def data(self):
        rng = Random()
        builders = [
            self._build_core2,
            self._build_core4,
            self._build_core6,
            self._build_core10,
        ]
        chosen_builder = rng.choice(builders)
        prompt_html, outtro = chosen_builder(rng)

        return {
            "prompt_html": prompt_html,
            "outtro": outtro,
        }