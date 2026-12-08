import os
import math
from random import SystemRandom
from sage.all import *


class Generator(BaseGenerator):
    def data(self):
        rng = SystemRandom()

        # Unit circle angles excluding quadrantal angles (0, pi/2, pi, 3pi/2)
        base_angles = [
            # Quadrant I
            (30, r"\frac{\pi}{6}", r"\pi", 6, 1),
            (45, r"\frac{\pi}{4}", r"\pi", 4, 1),
            (60, r"\frac{\pi}{3}", r"\pi", 3, 1),
            # Quadrant II
            (120, r"\frac{2\pi}{3}", r"2\pi", 3, 2),
            (135, r"\frac{3\pi}{4}", r"3\pi", 4, 2),
            (150, r"\frac{5\pi}{6}", r"5\pi", 6, 2),
            # Quadrant III
            (210, r"\frac{7\pi}{6}", r"7\pi", 6, 3),
            (225, r"\frac{5\pi}{4}", r"5\pi", 4, 3),
            (240, r"\frac{4\pi}{3}", r"4\pi", 3, 3),
            # Quadrant IV
            (300, r"\frac{5\pi}{3}", r"5\pi", 3, 4),
            (315, r"\frac{7\pi}{4}", r"7\pi", 4, 4),
            (330, r"\frac{11\pi}{6}", r"11\pi", 6, 4),
        ]

        unit_mode = rng.choice(["degrees", "radians"])
        deg_0, rad_0_tex, num_tex, den_val, quad_num = rng.choice(base_angles)
        n_rot = rng.choice([-3, -2, 2, 3])

        quad_roman = {1: "I", 2: "II", 3: "III", 4: "IV"}[quad_num]

        seed_id = getattr(self, "_seed", rng.randint(1000, 9999))
        assets_dir = "assets"
        os.makedirs(assets_dir, exist_ok=True)
        rel_img_path = f"assets/angle_{seed_id}.svg"

        rot_mag = abs(n_rot)
        rot_word = "full rotations" if rot_mag != 1 else "full rotation"
        prev_rot_mag = rot_mag - 1
        prev_rot_word = "full rotations" if prev_rot_mag != 1 else "full rotation"

        if unit_mode == "degrees":
            theta_deg = deg_0 + 360 * n_rot
            lpca_deg = deg_0
            ref_deg = {
                1: deg_0,
                2: 180 - deg_0,
                3: deg_0 - 180,
                4: 360 - deg_0,
            }[quad_num]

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
                quad_reason = (
                    rf"\text{{The least positive coterminal angle is }} {lpca_display}, "
                    rf"\text{{which lies strictly between }} 0^\circ \text{{ and }} 90^\circ. "
                    rf"\text{{Therefore, }} \theta \text{{ terminates in Quadrant I.}}"
                )
                ref_reason = (
                    rf"\text{{Because }} \theta \text{{ terminates in Quadrant I, the reference angle is the acute angle formed with the positive }} x\text{{-axis: }} \theta' = {lpca_display} = {ref_display}."
                )
            elif quad_num == 2:
                quad_reason = (
                    rf"\text{{The least positive coterminal angle is }} {lpca_display}, "
                    rf"\text{{which lies strictly between }} 90^\circ \text{{ and }} 180^\circ. "
                    rf"\text{{Therefore, }} \theta \text{{ terminates in Quadrant II.}}"
                )
                ref_reason = (
                    rf"\text{{Because }} \theta \text{{ terminates in Quadrant II, the reference angle is }} 180^\circ \text{{ minus the angle: }} \theta' = 180^\circ - {lpca_deg}^\circ = {ref_display}."
                )
            elif quad_num == 3:
                quad_reason = (
                    rf"\text{{The least positive coterminal angle is }} {lpca_display}, "
                    rf"\text{{which lies strictly between }} 180^\circ \text{{ and }} 270^\circ. "
                    rf"\text{{Therefore, }} \theta \text{{ terminates in Quadrant III.}}"
                )
                ref_reason = (
                    rf"\text{{Because }} \theta \text{{ terminates in Quadrant III, the reference angle is the amount beyond }} 180^\circ\text{{: }} \theta' = {lpca_deg}^\circ - 180^\circ = {ref_display}."
                )
            else:
                quad_reason = (
                    rf"\text{{The least positive coterminal angle is }} {lpca_display}, "
                    rf"\text{{which lies strictly between }} 270^\circ \text{{ and }} 360^\circ. "
                    rf"\text{{Therefore, }} \theta \text{{ terminates in Quadrant IV.}}"
                )
                ref_reason = (
                    rf"\text{{Because }} \theta \text{{ terminates in Quadrant IV, the reference angle is }} 360^\circ \text{{ minus the angle: }} \theta' = 360^\circ - {lpca_deg}^\circ = {ref_display}."
                )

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
                quad_reason = (
                    rf"\text{{The least positive coterminal angle is }} {lpca_display}, "
                    rf"\text{{which lies strictly between }} 0 \text{{ and }} \frac{{\pi}}{{2}}. "
                    rf"\text{{Therefore, }} \theta \text{{ terminates in Quadrant I.}}"
                )
                ref_reason = (
                    rf"\text{{Because }} \theta \text{{ terminates in Quadrant I, the reference angle equals the angle itself: }} \theta' = {lpca_display}."
                )
            elif quad_num == 2:
                r_n = int(den_val) - int(num_0)
                g_r = int(gcd(r_n, int(den_val)))
                ref_num, ref_den = r_n // g_r, int(den_val) // g_r
                ref_tex = fmt_frac_pi(ref_num, ref_den)
                quad_reason = (
                    rf"\text{{The least positive coterminal angle is }} {lpca_display}, "
                    rf"\text{{which lies strictly between }} \frac{{\pi}}{{2}} \text{{ and }} \pi. "
                    rf"\text{{Therefore, }} \theta \text{{ terminates in Quadrant II.}}"
                )
                ref_reason = (
                    rf"\text{{Because }} \theta \text{{ terminates in Quadrant II, the reference angle is }} \pi \text{{ minus the angle: }} \theta' = \pi - {lpca_display} = {ref_tex}."
                )
            elif quad_num == 3:
                r_n = int(num_0) - int(den_val)
                g_r = int(gcd(r_n, int(den_val)))
                ref_num, ref_den = r_n // g_r, int(den_val) // g_r
                ref_tex = fmt_frac_pi(ref_num, ref_den)
                quad_reason = (
                    rf"\text{{The least positive coterminal angle is }} {lpca_display}, "
                    rf"\text{{which lies strictly between }} \pi \text{{ and }} \frac{{3\pi}}{{2}}. "
                    rf"\text{{Therefore, }} \theta \text{{ terminates in Quadrant III.}}"
                )
                ref_reason = (
                    rf"\text{{Because }} \theta \text{{ terminates in Quadrant III, the reference angle is the amount beyond }} \pi\text{{: }} \theta' = {lpca_display} - \pi = {ref_tex}."
                )
            else:
                r_n = 2 * int(den_val) - int(num_0)
                g_r = int(gcd(r_n, int(den_val)))
                ref_num, ref_den = r_n // g_r, int(den_val) // g_r
                ref_tex = fmt_frac_pi(ref_num, ref_den)
                quad_reason = (
                    rf"\text{{The least positive coterminal angle is }} {lpca_display}, "
                    rf"\text{{which lies strictly between }} \frac{{3\pi}}{{2}} \text{{ and }} 2\pi. "
                    rf"\text{{Therefore, }} \theta \text{{ terminates in Quadrant IV.}}"
                )
                ref_reason = (
                    rf"\text{{Because }} \theta \text{{ terminates in Quadrant IV, the reference angle is }} 2\pi \text{{ minus the angle: }} \theta' = 2\pi - {lpca_display} = {ref_tex}."
                )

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

        init_x = cx + ray_len
        init_y = cy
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

        return {
            "theta_display": theta_display,
            "lpca_display": lpca_display,
            "quad_roman": quad_roman,
            "ref_display": ref_display,
            "outtro": outtro,
        }