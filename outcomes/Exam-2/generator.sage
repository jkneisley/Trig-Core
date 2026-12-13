import os
import math
from random import SystemRandom
from sage.all import *


class Generator(BaseGenerator):
    def data(self):
        rng = SystemRandom()

        def is_perfect_square(n):
            n = Integer(n)
            if n < 0:
                return False
            s = n.isqrt()
            return s * s == n

        def split_rad(D):
            D = Integer(D)
            if D == 0:
                return Integer(0), Integer(1)
            if is_perfect_square(D):
                return D.isqrt(), Integer(1)
            outside = Integer(1)
            inside = Integer(1)
            for p, exp in factor(D):
                outside *= p ** (exp // 2)
                if exp % 2 == 1:
                    inside *= p
            return outside, inside

        def fmt_term(coeff, rad):
            coeff = Integer(coeff)
            rad = Integer(rad)
            if rad == 1:
                return str(coeff)
            if coeff == 1:
                return rf"\sqrt{{{rad}}}"
            return rf"{coeff}\sqrt{{{rad}}}"

        def explicit_rad_steps(coeff, rad):
            coeff = Integer(coeff)
            rad = Integer(rad)
            out, inside = split_rad(rad)
            sq = out * out
            base = fmt_term(coeff, rad)
            if out == 1:
                return [base]
            steps = [base]
            if inside == 1:
                if coeff == 1:
                    steps.append(str(out))
                else:
                    steps.append(rf"{coeff} \cdot {out}")
                    steps.append(str(coeff * out))
                return steps
            if coeff == 1:
                steps.append(rf"\sqrt{{{sq} \cdot {inside}}}")
                steps.append(rf"{out}\sqrt{{{inside}}}")
            else:
                steps.append(rf"{coeff}\sqrt{{{sq} \cdot {inside}}}")
                steps.append(rf"{coeff} \cdot {out}\sqrt{{{inside}}}")
                steps.append(rf"{coeff * out}\sqrt{{{inside}}}")
            return steps

        def arrowhead_polygon(x1, y1, x2, y2, fill_color, length=8.5, spread=0.45):
            ang = math.atan2(y2 - y1, x2 - x1)
            ax1 = x2 - length * math.cos(ang - spread)
            ay1 = y2 - length * math.sin(ang - spread)
            ax2 = x2 - length * math.cos(ang + spread)
            ay2 = y2 - length * math.sin(ang + spread)
            return (
                f'<polygon points="{x2:.2f},{y2:.2f} {ax1:.2f},{ay1:.2f} {ax2:.2f},{ay2:.2f}" '
                f'fill="{fill_color}"/>'
            )

        def gen_core3():
            def fmt_raw_rad(D):
                D = Integer(D)
                if is_perfect_square(D):
                    return str(D.isqrt())
                return rf"\sqrt{{{D}}}"

            def build_ratio_chain(num_D, den_D):
                num_D = Integer(num_D)
                den_D = Integer(den_D)
                raw_num_tex = fmt_raw_rad(num_D)
                raw_den_tex = fmt_raw_rad(den_D)
                steps = [rf"\frac{{{raw_num_tex}}}{{{raw_den_tex}}}"]

                def add_step(s):
                    if s and s != steps[-1]:
                        steps.append(s)

                if not is_perfect_square(num_D) and not is_perfect_square(den_D):
                    g_rad = gcd(num_D, den_D)
                    if g_rad > 1:
                        rem_num = num_D // g_rad
                        rem_den = den_D // g_rad
                        if rem_den > 1:
                            factored_den = rf"\sqrt{{{g_rad}}} \cdot \sqrt{{{rem_den}}}"
                            add_step(rf"\frac{{{raw_num_tex}}}{{{factored_den}}}")
                            if rem_num == 1:
                                add_step(rf"\frac{{1}}{{\sqrt{{{rem_den}}}}}")
                            else:
                                add_step(rf"\frac{{\sqrt{{{rem_num}}}}}{{\sqrt{{{rem_den}}}}}")
                            num_D, den_D = rem_num, rem_den
                        elif rem_num > 1:
                            factored_num = rf"\sqrt{{{g_rad}}} \cdot \sqrt{{{rem_num}}}"
                            add_step(rf"\frac{{{factored_num}}}{{{raw_den_tex}}}")
                            if rem_den == 1:
                                add_step(rf"\sqrt{{{rem_num}}}")
                            else:
                                add_step(rf"\frac{{\sqrt{{{rem_num}}}}}{{\sqrt{{{rem_den}}}}}")
                            num_D, den_D = rem_num, rem_den
                        else:
                            add_step("1")
                            return " = ".join(steps)

                n_exp = explicit_rad_steps(1, num_D)
                d_exp = explicit_rad_steps(1, den_D)
                max_len = max(len(n_exp), len(d_exp))
                for idx in range(1, max_len):
                    n_str = n_exp[min(idx, len(n_exp) - 1)]
                    d_str = d_exp[min(idx, len(d_exp) - 1)]
                    add_step(rf"\frac{{{n_str}}}{{{d_str}}}")

                n_out, n_in = split_rad(num_D)
                d_out, d_in = split_rad(den_D)

                g1 = gcd(n_out, d_out)
                n_out //= g1
                d_out //= g1

                if d_out == 1 and d_in == 1:
                    add_step(fmt_term(n_out, n_in))
                    return " = ".join(steps)

                cur_num = fmt_term(n_out, n_in)
                cur_den = fmt_term(d_out, d_in)
                add_step(rf"\frac{{{cur_num}}}{{{cur_den}}}")

                if d_in > 1:
                    rad_tex = rf"\sqrt{{{d_in}}}"
                    add_step(rf"\frac{{{cur_num}}}{{{cur_den}}} \cdot \frac{{{rad_tex}}}{{{rad_tex}}}")
                    rat_den = d_out * d_in
                    if n_in == 1:
                        rat_num_coeff = n_out
                        rat_num_rad = d_in
                        add_step(rf"\frac{{{fmt_term(rat_num_coeff, rat_num_rad)}}}{{{rat_den}}}")
                    else:
                        prod_in = n_in * d_in
                        prod_steps = explicit_rad_steps(n_out, prod_in)
                        for p_str in prod_steps:
                            add_step(rf"\frac{{{p_str}}}{{{rat_den}}}")
                        p_out, p_in = split_rad(prod_in)
                        rat_num_coeff = n_out * p_out
                        rat_num_rad = p_in

                    g2 = gcd(rat_num_coeff, rat_den)
                    rat_num_coeff //= g2
                    rat_den //= g2

                    if rat_den == 1:
                        add_step(fmt_term(rat_num_coeff, rat_num_rad))
                    else:
                        add_step(rf"\frac{{{fmt_term(rat_num_coeff, rat_num_rad)}}}{{{rat_den}}}")

                return " = ".join(steps)

            mode = rng.choice(["triple", "small_int", "unsimp_rad", "mixed"])
            a_D, b_D, c_D = Integer(9), Integer(16), Integer(25)

            if mode == "triple":
                triples = [
                    (3, 4, 5), (4, 3, 5), (5, 12, 13), (12, 5, 13),
                    (8, 15, 17), (15, 8, 17), (7, 24, 25), (24, 7, 25),
                    (6, 8, 10), (8, 6, 10),
                ]
                a_val, b_val, c_val = rng.choice(triples)
                a_D, b_D, c_D = Integer(a_val**2), Integer(b_val**2), Integer(c_val**2)
            elif mode == "small_int":
                for _ in range(200):
                    missing_temp = rng.choice(["a", "b", "c"])
                    if missing_temp == "c":
                        a_val = rng.randint(1, 7)
                        b_val = rng.randint(1, 7)
                        c_sq = a_val**2 + b_val**2
                        if not is_perfect_square(c_sq):
                            a_D, b_D, c_D = Integer(a_val**2), Integer(b_val**2), Integer(c_sq)
                            break
                    elif missing_temp == "b":
                        a_val = rng.randint(1, 6)
                        c_val = rng.randint(a_val + 1, 7)
                        b_sq = c_val**2 - a_val**2
                        if not is_perfect_square(b_sq):
                            a_D, b_D, c_D = Integer(a_val**2), Integer(b_sq), Integer(c_val**2)
                            break
                    else:
                        b_val = rng.randint(1, 6)
                        c_val = rng.randint(b_val + 1, 7)
                        a_sq = c_val**2 - b_val**2
                        if not is_perfect_square(a_sq):
                            a_D, b_D, c_D = Integer(a_sq), Integer(b_val**2), Integer(c_val**2)
                            break
            elif mode == "unsimp_rad":
                unsimp_pool = [8, 12, 18, 20, 24, 27, 28, 32]
                clean_pool = [2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 16, 18, 20, 24, 25, 27, 28, 32, 36, 40, 45, 48, 50]
                for _ in range(200):
                    cand_a = Integer(rng.choice(unsimp_pool))
                    cand_b = Integer(rng.choice(clean_pool))
                    if cand_a == cand_b and rng.random() < 0.5:
                        continue
                    cand_c = cand_a + cand_b
                    if cand_c <= 54:
                        if rng.random() < 0.5:
                            a_D, b_D, c_D = cand_b, cand_a, cand_c
                        else:
                            a_D, b_D, c_D = cand_a, cand_b, cand_c
                        break
            else:
                whole_pool = [1, 2, 3, 4, 5, 6, 7]
                rad_pool = [8, 12, 18, 20, 24, 27, 28, 32]
                for _ in range(200):
                    subcase = rng.choice(["legs_to_hyp", "leg_hyp_to_leg"])
                    w = Integer(rng.choice(whole_pool))
                    r_D = Integer(rng.choice(rad_pool))
                    w_D = w**2
                    if subcase == "legs_to_hyp":
                        cand_c = w_D + r_D
                        if cand_c <= 64 and not is_perfect_square(cand_c):
                            a_D, b_D, c_D = (w_D, r_D, cand_c) if rng.random() < 0.5 else (r_D, w_D, cand_c)
                            break
                    else:
                        if r_D > w_D and (r_D - w_D) <= 45 and not is_perfect_square(r_D - w_D):
                            other_D = r_D - w_D
                            a_D, b_D, c_D = (w_D, other_D, r_D) if rng.random() < 0.5 else (other_D, w_D, r_D)
                            break
                        elif (w_D + r_D) <= 64 and not is_perfect_square(w_D + r_D):
                            cand_c = w_D + r_D
                            a_D, b_D, c_D = (w_D, r_D, cand_c) if rng.random() < 0.5 else (r_D, w_D, cand_c)
                            break

            missing = rng.choice(["a", "b", "c"])
            a_prompt = fmt_raw_rad(a_D)
            b_prompt = fmt_raw_rad(b_D)
            c_prompt = fmt_raw_rad(c_D)

            if missing == "c":
                given_tex = rf"a = {a_prompt} \text{{ and }} b = {b_prompt}"
                pyth_steps = [
                    r"a^2 + b^2 = c^2",
                    rf"\left({a_prompt}\right)^2 + \left({b_prompt}\right)^2 = c^2",
                    rf"{a_D} + {b_D} = c^2",
                    rf"c^2 = {c_D}",
                    "c = " + " = ".join(explicit_rad_steps(1, c_D)),
                ]
            elif missing == "b":
                given_tex = rf"a = {a_prompt} \text{{ and }} c = {c_prompt}"
                pyth_steps = [
                    r"a^2 + b^2 = c^2",
                    rf"\left({a_prompt}\right)^2 + b^2 = \left({c_prompt}\right)^2",
                    rf"{a_D} + b^2 = {c_D}",
                    rf"b^2 = {c_D} - {a_D}",
                    rf"b^2 = {b_D}",
                    "b = " + " = ".join(explicit_rad_steps(1, b_D)),
                ]
            else:
                given_tex = rf"b = {b_prompt} \text{{ and }} c = {c_prompt}"
                pyth_steps = [
                    r"a^2 + b^2 = c^2",
                    rf"a^2 + \left({b_prompt}\right)^2 = \left({c_prompt}\right)^2",
                    rf"a^2 + {b_D} = {c_D}",
                    rf"a^2 = {c_D} - {b_D}",
                    rf"a^2 = {a_D}",
                    "a = " + " = ".join(explicit_rad_steps(1, a_D)),
                ]

            trig_lines = [
                rf"\sin A = {build_ratio_chain(a_D, c_D)}",
                rf"\cos A = {build_ratio_chain(b_D, c_D)}",
                rf"\tan A = {build_ratio_chain(a_D, b_D)}",
                rf"\sin B = {build_ratio_chain(b_D, c_D)}",
                rf"\cos B = {build_ratio_chain(a_D, c_D)}",
                rf"\tan B = {build_ratio_chain(b_D, a_D)}",
            ]

            prompt_p1 = (
                f"Label a right triangle using standard labeling (where side <m>a</m> is opposite angle <m>A</m>, "
                f"side <m>b</m> is opposite angle <m>B</m>, and hypotenuse <m>c</m> is opposite right angle <m>C</m>) "
                f"with <m>{given_tex}</m>."
            )
            prompt_p2 = (
                "Find the exact values of <m>\\sin A</m>, <m>\\cos A</m>, <m>\\tan A</m>, <m>\\sin B</m>, "
                "<m>\\cos B</m>, and <m>\\tan B</m>. Simplify all radicals and rationalize all denominators."
            )

            outtro_parts = ["<outtro>"]
            for step in pyth_steps:
                outtro_parts.append(rf"    <p><m>{step}</m></p>")
            for line in trig_lines:
                outtro_parts.append(rf"    <p><m>{line}</m></p>")
            outtro_parts.append("</outtro>")
            return prompt_p1, prompt_p2, "\n".join(outtro_parts)

        def gen_core5():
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
            chosen = rng.choice(trig_configs)
            prompt_p1 = (
                f"Sketch the graph of the {chosen['name']} function (<m>y = {chosen['symbol']}(x)</m>) over one period."
            )
            prompt_p2 = "Include the five key features of the graph."
            outtro_lines = [
                "<outtro>",
                rf'    <p><image source="{chosen["image"]}"/></p>',
                "    <list>",
            ]
            for feat in chosen["features"]:
                outtro_lines.append(rf"        <item><p><m>{feat}</m></p></item>")
            outtro_lines.append("    </list>")
            outtro_lines.append("</outtro>")
            return prompt_p1, prompt_p2, "\n".join(outtro_lines)

        def gen_core7():
            base_angles = [
                (30, r"\frac{\pi}{6}", 6, 1),
                (45, r"\frac{\pi}{4}", 4, 1),
                (60, r"\frac{\pi}{3}", 3, 1),
                (120, r"\frac{2\pi}{3}", 3, 2),
                (135, r"\frac{3\pi}{4}", 4, 2),
                (150, r"\frac{5\pi}{6}", 6, 2),
                (210, r"\frac{7\pi}{6}", 6, 3),
                (225, r"\frac{5\pi}{4}", 4, 3),
                (240, r"\frac{4\pi}{3}", 3, 3),
                (300, r"\frac{5\pi}{3}", 3, 4),
                (315, r"\frac{7\pi}{4}", 4, 4),
                (330, r"\frac{11\pi}{6}", 6, 4),
            ]
            unit_mode = rng.choice(["degrees", "radians"])
            deg_0, rad_0_tex, den_val, quad_num = rng.choice(base_angles)
            n_rot = rng.choice([-3, -2, 2, 3])
            quad_roman = {1: "I", 2: "II", 3: "III", 4: "IV"}[quad_num]

            seed_id = rng.randint(100000, 999999)
            os.makedirs("assets", exist_ok=True)
            rel_img_path = f"assets/angle_{seed_id}.svg"

            rot_mag = abs(n_rot)
            rot_word = "full rotations" if rot_mag != 1 else "full rotation"
            prev_rot_mag = rot_mag - 1
            prev_rot_word = "full rotations" if prev_rot_mag != 1 else "full rotation"

            if unit_mode == "degrees":
                theta_deg = deg_0 + 360 * n_rot
                lpca_deg = deg_0
                ref_deg = {1: deg_0, 2: 180 - deg_0, 3: deg_0 - 180, 4: 360 - deg_0}[quad_num]
                theta_display = rf"{theta_deg}^\circ"
                lpca_display = rf"{lpca_deg}^\circ"
                ref_display = rf"{ref_deg}^\circ"

                if n_rot > 0:
                    dir_word = "counterclockwise"
                    lpca_calc_math = rf"\theta - {rot_mag}(360^\circ) = {theta_deg}^\circ - {360 * rot_mag}^\circ = {lpca_deg}^\circ"
                    sketch_words = (
                        f"The angle has its vertex at the origin (0, 0), its initial side along the positive x-axis, "
                        f"and rotates {dir_word} by {rot_mag} {rot_word} plus {lpca_deg} degrees to terminate in Quadrant {quad_roman}."
                    )
                    lpca_words = (
                        f"Subtracting {rot_mag} {rot_word} ({360 * rot_mag} degrees) removes the full counterclockwise turns "
                        f"to give the least positive coterminal angle {lpca_deg} degrees."
                    )
                else:
                    dir_word = "clockwise"
                    cw_rem_deg = 360 - deg_0
                    lpca_calc_math = rf"\theta + {rot_mag}(360^\circ) = {theta_deg}^\circ + {360 * rot_mag}^\circ = {lpca_deg}^\circ"
                    sketch_words = (
                        f"The angle has its vertex at the origin (0, 0), its initial side along the positive x-axis, "
                        f"and rotates {dir_word} by more than {prev_rot_mag} {prev_rot_word} and less than {rot_mag} {rot_word} "
                        f"({prev_rot_mag} {prev_rot_word} plus {cw_rem_deg} degrees clockwise) to terminate in Quadrant {quad_roman}."
                    )
                    lpca_words = (
                        f"Although the angle measures less than {rot_mag} full clockwise rotations, adding {rot_mag} {rot_word} "
                        f"({360 * rot_mag} degrees) is required to move into the positive range and obtain the least positive coterminal angle {lpca_deg} degrees."
                    )

                if quad_num == 1:
                    quad_reason = rf"\text{{The least positive coterminal angle is }} {lpca_display}, \text{{which lies strictly between }} 0^\circ \text{{ and }} 90^\circ. \text{{Therefore, }} \theta \text{{ terminates in Quadrant I.}}"
                    ref_reason = rf"\text{{Because }} \theta \text{{ terminates in Quadrant I, the reference angle is the acute angle formed with the positive }} x\text{{-axis: }} \theta' = {lpca_display} = {ref_display}."
                elif quad_num == 2:
                    quad_reason = rf"\text{{The least positive coterminal angle is }} {lpca_display}, \text{{which lies strictly between }} 90^\circ \text{{ and }} 180^\circ. \text{{Therefore, }} \theta \text{{ terminates in Quadrant II.}}"
                    ref_reason = rf"\text{{Because }} \theta \text{{ terminates in Quadrant II, the reference angle is }} 180^\circ \text{{ minus the angle: }} \theta' = 180^\circ - {lpca_deg}^\circ = {ref_display}."
                elif quad_num == 3:
                    quad_reason = rf"\text{{The least positive coterminal angle is }} {lpca_display}, \text{{which lies strictly between }} 180^\circ \text{{ and }} 270^\circ. \text{{Therefore, }} \theta \text{{ terminates in Quadrant III.}}"
                    ref_reason = rf"\text{{Because }} \theta \text{{ terminates in Quadrant III, the reference angle is the amount beyond }} 180^\circ\text{{: }} \theta' = {lpca_deg}^\circ - 180^\circ = {ref_display}."
                else:
                    quad_reason = rf"\text{{The least positive coterminal angle is }} {lpca_display}, \text{{which lies strictly between }} 270^\circ \text{{ and }} 360^\circ. \text{{Therefore, }} \theta \text{{ terminates in Quadrant IV.}}"
                    ref_reason = rf"\text{{Because }} \theta \text{{ terminates in Quadrant IV, the reference angle is }} 360^\circ \text{{ minus the angle: }} \theta' = 360^\circ - {lpca_deg}^\circ = {ref_display}."

                theta_rad_exact = float(theta_deg) * math.pi / 180.0
            else:
                num_0 = Integer(deg_0) // Integer(30) if den_val == 6 else (
                    Integer(deg_0) // Integer(45) if den_val == 4 else Integer(deg_0) // Integer(60)
                )
                num_theta = int(num_0) + 2 * n_rot * int(den_val)
                g_th = int(gcd(abs(num_theta), int(den_val)))
                s_num_th = num_theta // g_th
                s_den_th = int(den_val) // g_th

                def fmt_frac_pi(n_val, d_val):
                    if d_val == 1:
                        if n_val == 1:
                            return r"\pi"
                        if n_val == -1:
                            return r"-\pi"
                        return rf"{n_val}\pi"
                    sign_prefix = "-" if n_val < 0 else ""
                    abs_n = abs(n_val)
                    num_part = "" if abs_n == 1 else str(abs_n)
                    return rf"{sign_prefix}\frac{{{num_part}\pi}}{{{d_val}}}"

                theta_display = fmt_frac_pi(s_num_th, s_den_th)
                lpca_display = rad_0_tex

                if quad_num == 1:
                    ref_num, ref_den = int(num_0), int(den_val)
                    quad_reason = rf"\text{{The least positive coterminal angle is }} {lpca_display}, \text{{which lies strictly between }} 0 \text{{ and }} \frac{{\pi}}{{2}}. \text{{Therefore, }} \theta \text{{ terminates in Quadrant I.}}"
                    ref_reason = rf"\text{{Because }} \theta \text{{ terminates in Quadrant I, the reference angle equals the angle itself: }} \theta' = {lpca_display}."
                elif quad_num == 2:
                    r_n = int(den_val) - int(num_0)
                    g_r = int(gcd(r_n, int(den_val)))
                    ref_num, ref_den = r_n // g_r, int(den_val) // g_r
                    ref_tex = fmt_frac_pi(ref_num, ref_den)
                    quad_reason = rf"\text{{The least positive coterminal angle is }} {lpca_display}, \text{{which lies strictly between }} \frac{{\pi}}{{2}} \text{{ and }} \pi. \text{{Therefore, }} \theta \text{{ terminates in Quadrant II.}}"
                    ref_reason = rf"\text{{Because }} \theta \text{{ terminates in Quadrant II, the reference angle is }} \pi \text{{ minus the angle: }} \theta' = \pi - {lpca_display} = {ref_tex}."
                elif quad_num == 3:
                    r_n = int(num_0) - int(den_val)
                    g_r = int(gcd(r_n, int(den_val)))
                    ref_num, ref_den = r_n // g_r, int(den_val) // g_r
                    ref_tex = fmt_frac_pi(ref_num, ref_den)
                    quad_reason = rf"\text{{The least positive coterminal angle is }} {lpca_display}, \text{{which lies strictly between }} \pi \text{{ and }} \frac{{3\pi}}{{2}}. \text{{Therefore, }} \theta \text{{ terminates in Quadrant III.}}"
                    ref_reason = rf"\text{{Because }} \theta \text{{ terminates in Quadrant III, the reference angle is the amount beyond }} \pi\text{{: }} \theta' = {lpca_display} - \pi = {ref_tex}."
                else:
                    r_n = 2 * int(den_val) - int(num_0)
                    g_r = int(gcd(r_n, int(den_val)))
                    ref_num, ref_den = r_n // g_r, int(den_val) // g_r
                    ref_tex = fmt_frac_pi(ref_num, ref_den)
                    quad_reason = rf"\text{{The least positive coterminal angle is }} {lpca_display}, \text{{which lies strictly between }} \frac{{3\pi}}{{2}} \text{{ and }} 2\pi. \text{{Therefore, }} \theta \text{{ terminates in Quadrant IV.}}"
                    ref_reason = rf"\text{{Because }} \theta \text{{ terminates in Quadrant IV, the reference angle is }} 2\pi \text{{ minus the angle: }} \theta' = 2\pi - {lpca_display} = {ref_tex}."

                ref_display = fmt_frac_pi(ref_num, ref_den)
                shift_tex = fmt_frac_pi(2 * rot_mag * s_den_th, s_den_th)

                if n_rot > 0:
                    dir_word = "counterclockwise"
                    lpca_calc_math = rf"\theta - {rot_mag}(2\pi) = {theta_display} - {shift_tex} = {lpca_display}"
                    sketch_words = (
                        f"The angle has its vertex at the origin (0, 0), its initial side along the positive x-axis, "
                        f"and rotates {dir_word} by {rot_mag} {rot_word} plus {deg_0} degrees to terminate in Quadrant {quad_roman}."
                    )
                    lpca_words = (
                        f"Subtracting {rot_mag} {rot_word} ({shift_tex}) removes the full counterclockwise turns "
                        f"to give the least positive coterminal angle."
                    )
                else:
                    dir_word = "clockwise"
                    cw_rem_deg = 360 - deg_0
                    lpca_calc_math = rf"\theta + {rot_mag}(2\pi) = {theta_display} + {shift_tex} = {lpca_display}"
                    sketch_words = (
                        f"The angle has its vertex at the origin (0, 0), its initial side along the positive x-axis, "
                        f"and rotates {dir_word} by more than {prev_rot_mag} {prev_rot_word} and less than {rot_mag} {rot_word} "
                        f"({prev_rot_mag} {prev_rot_word} plus {cw_rem_deg} degrees clockwise) to terminate in Quadrant {quad_roman}."
                    )
                    lpca_words = (
                        f"Although the angle measures less than {rot_mag} full clockwise rotations, adding {rot_mag} {rot_word} ({shift_tex}) "
                        f"is required to move into the positive range and obtain the least positive coterminal angle."
                    )

                theta_rad_exact = float(s_num_th) * math.pi / float(s_den_th)

            size = 260
            cx, cy = size / 2.0, size / 2.0
            axis_limit = size - 16.0
            ray_len = 104.0
            min_r = 22.0

            steps_n = max(120, int(abs(theta_rad_exact) / (math.pi / 36)))
            spiral_pts = []
            for k in range(steps_n + 1):
                frac = k / steps_n
                t_val = frac * theta_rad_exact
                r_val = min_r + frac * (ray_len * 0.85 - min_r)
                px = cx + r_val * math.cos(t_val)
                py = cy - r_val * math.sin(t_val)
                spiral_pts.append(f"{px:.2f},{py:.2f}")

            init_x, init_y = cx + ray_len, cy
            init_arrow = arrowhead_polygon(cx, cy, init_x, init_y, "#dc2626")
            term_x = cx + ray_len * math.cos(theta_rad_exact)
            term_y = cy - ray_len * math.sin(theta_rad_exact)
            term_arrow = arrowhead_polygon(cx, cy, term_x, term_y, "#dc2626")
            end_x, end_y = [float(v) for v in spiral_pts[-1].split(",")]
            prev_x, prev_y = [float(v) for v in spiral_pts[-2].split(",")]
            spiral_arrow = arrowhead_polygon(prev_x, prev_y, end_x, end_y, "#2563eb")

            svg_content = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">
  <rect x="0" y="0" width="{size}" height="{size}" fill="#ffffff" stroke="#e2e8f0" stroke-width="1"/>
  <line x1="16" y1="{cy}" x2="{axis_limit}" y2="{cy}" stroke="#000000" stroke-width="1.4"/>
  <line x1="{cx}" y1="16" x2="{cx}" y2="{axis_limit}" stroke="#000000" stroke-width="1.4"/>
  <text x="{size - 22}" y="{cy - 6}" font-family="sans-serif" font-size="11" fill="#000000">x</text>
  <text x="{cx + 6}" y="24" font-family="sans-serif" font-size="11" fill="#000000">y</text>
  <polyline points="{" ".join(spiral_pts)}" fill="none" stroke="#2563eb" stroke-width="1.6"/>
  {spiral_arrow}
  <line x1="{cx}" y1="{cy}" x2="{init_x:.2f}" y2="{init_y:.2f}" stroke="#dc2626" stroke-width="2.2"/>
  {init_arrow}
  <line x1="{cx}" y1="{cy}" x2="{term_x:.2f}" y2="{term_y:.2f}" stroke="#dc2626" stroke-width="2.2"/>
  {term_arrow}
  <circle cx="{cx}" cy="{cy}" r="3.5" fill="#000000"/>
</svg>
"""
            with open(rel_img_path, "w", encoding="utf-8") as f:
                f.write(svg_content)

            prompt_p1 = f"An angle <m>\\theta</m> has measure <m>{theta_display}</m>."
            prompt_p2 = (
                "Sketch <m>\\theta</m> in standard position, find the least positive angle coterminal with <m>\\theta</m>, "
                "state the quadrant in which <m>\\theta</m> terminates, and find the reference angle of <m>\\theta</m>."
            )

            outtro = (
                "<outtro>\n"
                f'    <p><image source="{rel_img_path}"/></p>\n'
                f"    <p>{sketch_words}</p>\n"
                f"    <p><m>{lpca_calc_math}</m></p>\n"
                f"    <p>{lpca_words}</p>\n"
                f"    <p><m>{quad_reason}</m></p>\n"
                f"    <p><m>{ref_reason}</m></p>\n"
                "</outtro>"
            )
            return prompt_p1, prompt_p2, outtro

        def gen_core8():
            int_mags = [1, 2, 3, 4, 5, 6, 7, 8]
            sqfree_rads = [2, 3, 5, 6, 7, 10, 11, 13, 14, 15, 17, 19, 21, 22, 23]

            def make_coord(use_rad):
                sgn = rng.choice([-1, 1])
                sign_prefix = "-" if sgn < 0 else ""
                if not use_rad:
                    m = rng.choice(int_mags)
                    return {"sign": sgn, "sq": Integer(m * m), "val": float(sgn * m), "tex": f"{sign_prefix}{m}", "svg": f"{sign_prefix}{m}"}
                d = rng.choice(sqfree_rads)
                return {"sign": sgn, "sq": Integer(d), "val": float(sgn) * math.sqrt(float(d)), "tex": rf"{sign_prefix}\sqrt{{{d}}}", "svg": f"{sign_prefix}\u221a{d}"}

            def all_factors_at_most_two_digits(vals):
                for v in vals:
                    iv = abs(int(v))
                    if iv >= 100:
                        return False
                    if iv > 1:
                        for p, _ in factor(Integer(iv)):
                            if int(p) >= 100:
                                return False
                return True

            x_obj, y_obj = make_coord(False), make_coord(False)
            for _ in range(300):
                coord_mode = rng.choice(["both_int", "one_rad", "both_rad"])
                if coord_mode == "both_int":
                    cand_x, cand_y = make_coord(False), make_coord(False)
                elif coord_mode == "one_rad":
                    cand_x, cand_y = (make_coord(True), make_coord(False)) if rng.choice([True, False]) else (make_coord(False), make_coord(True))
                else:
                    cand_x, cand_y = make_coord(True), make_coord(True)

                c_r_sq = cand_x["sq"] + cand_y["sq"]
                c_r_out, c_r_in = split_rad(c_r_sq)
                c_x_out, c_x_in = split_rad(cand_x["sq"])
                c_y_out, c_y_in = split_rad(cand_y["sq"])

                check_nums = [
                    cand_x["sq"], cand_y["sq"], c_r_sq, c_r_out, c_r_in,
                    c_x_out, c_x_in, c_y_out, c_y_in,
                    c_r_out * c_r_in, c_x_out * c_x_in, c_y_out * c_y_in,
                    c_x_in * c_r_in, c_y_in * c_r_in, c_x_in * c_y_in,
                ]
                if all_factors_at_most_two_digits(check_nums):
                    x_obj, y_obj = cand_x, cand_y
                    break

            x_sq, y_sq = x_obj["sq"], y_obj["sq"]
            r_sq = x_sq + y_sq
            r_out, r_in = split_rad(r_sq)
            r_simp_chain = " = ".join(explicit_rad_steps(1, r_sq))
            r_steps_tex = (
                rf"r = \sqrt{{x^2 + y^2}} = \sqrt{{\left({x_obj['tex']}\right)^2 + \left({y_obj['tex']}\right)^2}} "
                rf"= \sqrt{{{x_sq} + {y_sq}}} = {r_simp_chain}"
            )

            def build_trig_eval(def_tex, num_sign, num_coeff, num_rad, den_sign, den_coeff, den_rad):
                num_coeff, num_rad = Integer(num_coeff), Integer(num_rad)
                den_coeff, den_rad = Integer(den_coeff), Integer(den_rad)
                s_str = "-" if (num_sign * den_sign) < 0 else ""
                raw_num_str = ("-" if num_sign < 0 else "") + fmt_term(num_coeff, num_rad)
                raw_den_str = ("-" if den_sign < 0 else "") + fmt_term(den_coeff, den_rad)
                steps = [def_tex, rf"\frac{{{raw_num_str}}}{{{raw_den_str}}}"]

                def add_step(expr):
                    if expr != steps[-1]:
                        steps.append(expr)

                if num_rad > 1 and den_rad > 1:
                    g_rad = gcd(num_rad, den_rad)
                    if g_rad > 1:
                        rem_n_rad = num_rad // g_rad
                        rem_d_rad = den_rad // g_rad
                        n_split_tex = fmt_term(num_coeff, g_rad) + (rf"\sqrt{{{rem_n_rad}}}" if rem_n_rad > 1 else "")
                        d_split_tex = fmt_term(den_coeff, g_rad) + (rf"\sqrt{{{rem_d_rad}}}" if rem_d_rad > 1 else "")
                        add_step(rf"{s_str}\frac{{{n_split_tex}}}{{{d_split_tex}}}")
                        num_rad, den_rad = rem_n_rad, rem_d_rad
                        add_step(rf"{s_str}\frac{{{fmt_term(num_coeff, num_rad)}}}{{{fmt_term(den_coeff, den_rad)}}}")

                g1 = gcd(num_coeff, den_coeff)
                num_coeff //= g1
                den_coeff //= g1

                if den_coeff == 1 and den_rad == 1:
                    add_step(rf"{s_str}{fmt_term(num_coeff, num_rad)}")
                    return " = ".join(steps)

                cur_num = fmt_term(num_coeff, num_rad)
                cur_den = fmt_term(den_coeff, den_rad)
                add_step(rf"{s_str}\frac{{{cur_num}}}{{{cur_den}}}")

                if den_rad > 1:
                    rad_tex = rf"\sqrt{{{den_rad}}}"
                    add_step(rf"{s_str}\frac{{{cur_num}}}{{{cur_den}}} \cdot \frac{{{rad_tex}}}{{{rad_tex}}}")
                    rat_den = den_coeff * den_rad
                    if num_rad == 1:
                        rat_num_coeff, rat_num_rad = num_coeff, den_rad
                        add_step(rf"{s_str}\frac{{{fmt_term(rat_num_coeff, rat_num_rad)}}}{{{rat_den}}}")
                    else:
                        prod_in = num_rad * den_rad
                        for p_str in explicit_rad_steps(num_coeff, prod_in):
                            add_step(rf"{s_str}\frac{{{p_str}}}{{{rat_den}}}")
                        p_out, p_in = split_rad(prod_in)
                        rat_num_coeff, rat_num_rad = num_coeff * p_out, p_in

                    g2 = gcd(rat_num_coeff, rat_den)
                    rat_num_coeff //= g2
                    rat_den //= g2

                    if rat_den == 1:
                        add_step(rf"{s_str}{fmt_term(rat_num_coeff, rat_num_rad)}")
                    else:
                        add_step(rf"{s_str}\frac{{{fmt_term(rat_num_coeff, rat_num_rad)}}}{{{rat_den}}}")

                return " = ".join(steps)

            x_coeff, x_rad = (Integer(int(round(abs(x_obj["val"])))), Integer(1)) if x_obj["sq"].is_square() else (Integer(1), x_obj["sq"])
            y_coeff, y_rad = (Integer(int(round(abs(y_obj["val"])))), Integer(1)) if y_obj["sq"].is_square() else (Integer(1), y_obj["sq"])

            trig_specs = {
                "sin": (r"\sin\theta", r"\sin\theta = \frac{y}{r}", (y_obj["sign"], y_coeff, y_rad), (1, r_out, r_in)),
                "cos": (r"\cos\theta", r"\cos\theta = \frac{x}{r}", (x_obj["sign"], x_coeff, x_rad), (1, r_out, r_in)),
                "tan": (r"\tan\theta", r"\tan\theta = \frac{y}{x}", (y_obj["sign"], y_coeff, y_rad), (x_obj["sign"], x_coeff, x_rad)),
                "csc": (r"\csc\theta", r"\csc\theta = \frac{r}{y}", (1, r_out, r_in), (y_obj["sign"], y_coeff, y_rad)),
                "sec": (r"\sec\theta", r"\sec\theta = \frac{r}{x}", (1, r_out, r_in), (x_obj["sign"], x_coeff, x_rad)),
                "cot": (r"\cot\theta", r"\cot\theta = \frac{x}{y}", (x_obj["sign"], x_coeff, x_rad), (y_obj["sign"], y_coeff, y_rad)),
            }

            chosen_keys = rng.sample(list(trig_specs.keys()), 2)
            trig1_prompt = trig_specs[chosen_keys[0]][0]
            trig2_prompt = trig_specs[chosen_keys[1]][0]
            trig_eval_lines = [
                build_trig_eval(
                    trig_specs[k][1],
                    trig_specs[k][2][0], trig_specs[k][2][1], trig_specs[k][2][2],
                    trig_specs[k][3][0], trig_specs[k][3][1], trig_specs[k][3][2],
                )
                for k in chosen_keys
            ]

            seed_id = rng.randint(100000, 999999)
            os.makedirs("assets", exist_ok=True)
            rel_img_path = f"assets/point_angle_{seed_id}.svg"

            size = 280
            cx, cy = size / 2.0, size / 2.0
            scale = 11.5
            axis_half = 122.0

            xv, yv = x_obj["val"], y_obj["val"]
            px, py = cx + xv * scale, cy - yv * scale
            theta_pos = math.atan2(yv, xv)
            if theta_pos <= 0:
                theta_pos += 2.0 * math.pi

            dist_pt = math.hypot(xv, yv)
            ray_units = min(10.2, max(dist_pt + 1.4, 7.5))
            term_x = cx + ray_units * scale * math.cos(theta_pos)
            term_y = cy - ray_units * scale * math.sin(theta_pos)
            init_x, init_y = cx + 10.2 * scale, cy

            arc_r = 26.0
            arc_steps = max(48, int(theta_pos / (math.pi / 36)))
            arc_pts = [f"{cx + arc_r * math.cos((k / arc_steps) * theta_pos):.2f},{cy - arc_r * math.sin((k / arc_steps) * theta_pos):.2f}" for k in range(arc_steps + 1)]
            arc_end_x, arc_end_y = [float(v) for v in arc_pts[-1].split(",")]
            arc_prev_x, arc_prev_y = [float(v) for v in arc_pts[-2].split(",")]
            arc_arrow = arrowhead_polygon(arc_prev_x, arc_prev_y, arc_end_x, arc_end_y, "#2563eb", length=7.5, spread=0.45)

            init_arrow = arrowhead_polygon(cx, cy, init_x, init_y, "#dc2626")
            term_arrow = arrowhead_polygon(cx, cy, term_x, term_y, "#dc2626")

            x_tick_y1, x_tick_y2 = cy - 4.5, cy + 4.5
            x_label_y = cy + 16.0 if yv >= 0 else cy - 8.0
            y_tick_x1, y_tick_x2 = cx - 4.5, cx + 4.5
            y_label_x = cx - 8.0 if xv >= 0 else cx + 8.0
            y_anchor = "end" if xv >= 0 else "start"

            pt_label_x = px + (8.0 if xv >= 0 else -8.0)
            pt_label_y = py + (-8.0 if yv >= 0 else 15.0)
            pt_anchor = "start" if xv >= 0 else "end"
            pt_text = f"({x_obj['svg']}, {y_obj['svg']})"

            svg_content = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}" width="{size}" height="{size}">
  <rect x="0" y="0" width="{size}" height="{size}" fill="#ffffff" stroke="#e2e8f0" stroke-width="1"/>
  <line x1="{cx - axis_half}" y1="{cy}" x2="{cx + axis_half}" y2="{cy}" stroke="#000000" stroke-width="1.3"/>
  <line x1="{cx}" y1="{cy - axis_half}" x2="{cx}" y2="{cy + axis_half}" stroke="#000000" stroke-width="1.3"/>
  <text x="{cx + axis_half - 4}" y="{cy - 6}" font-family="sans-serif" font-size="11" fill="#000000">x</text>
  <text x="{cx + 6}" y="{cy - axis_half + 10}" font-family="sans-serif" font-size="11" fill="#000000">y</text>
  <line x1="{px:.2f}" y1="{x_tick_y1:.2f}" x2="{px:.2f}" y2="{x_tick_y2:.2f}" stroke="#000000" stroke-width="1.3"/>
  <text x="{px:.2f}" y="{x_label_y:.2f}" text-anchor="middle" font-family="sans-serif" font-size="11" fill="#000000">{x_obj['svg']}</text>
  <line x1="{y_tick_x1:.2f}" y1="{py:.2f}" x2="{y_tick_x2:.2f}" y2="{py:.2f}" stroke="#000000" stroke-width="1.3"/>
  <text x="{y_label_x:.2f}" y="{py + 4:.2f}" text-anchor="{y_anchor}" font-family="sans-serif" font-size="11" fill="#000000">{y_obj['svg']}</text>
  <polyline points="{" ".join(arc_pts)}" fill="none" stroke="#2563eb" stroke-width="1.7"/>
  {arc_arrow}
  <line x1="{cx}" y1="{cy}" x2="{init_x:.2f}" y2="{init_y:.2f}" stroke="#dc2626" stroke-width="2.2"/>
  {init_arrow}
  <line x1="{cx}" y1="{cy}" x2="{term_x:.2f}" y2="{term_y:.2f}" stroke="#dc2626" stroke-width="2.2"/>
  {term_arrow}
  <circle cx="{cx}" cy="{cy}" r="3.2" fill="#000000"/>
  <circle cx="{px:.2f}" cy="{py:.2f}" r="4.2" fill="#dc2626" stroke="#000000" stroke-width="0.9"/>
  <text x="{pt_label_x:.2f}" y="{pt_label_y:.2f}" text-anchor="{pt_anchor}" font-family="sans-serif" font-size="11" font-weight="bold" fill="#0f172a">{pt_text}</text>
</svg>
"""
            with open(rel_img_path, "w", encoding="utf-8") as f:
                f.write(svg_content)

            point_tex = rf"\left({x_obj['tex']}, {y_obj['tex']}\right)"
            prompt_p1 = f"The point <m>{point_tex}</m> lies on the terminal side of an angle <m>\\theta</m> in standard position."
            prompt_p2 = (
                f"Sketch the angle <m>\\theta</m> in standard position, and find the exact values of "
                f"<m>{trig1_prompt}</m> and <m>{trig2_prompt}</m>. Simplify all radicals and rationalize all denominators."
            )

            outtro_lines = [
                "<outtro>",
                rf'    <p><image source="{rel_img_path}"/></p>',
                rf"    <p><m>{r_steps_tex}</m></p>",
            ]
            for line in trig_eval_lines:
                outtro_lines.append(rf"    <p><m>{line}</m></p>")
            outtro_lines.append("</outtro>")
            return prompt_p1, prompt_p2, "\n".join(outtro_lines)

        selected_gen = rng.choice([gen_core3, gen_core5, gen_core7, gen_core8])
        prompt_p1, prompt_p2, outtro = selected_gen()

        return {
            "prompt_p1": prompt_p1,
            "prompt_p2": prompt_p2,
            "outtro": outtro,
        }