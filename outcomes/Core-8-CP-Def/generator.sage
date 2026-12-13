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

        # Keep coordinates on a 10x10 grid and avoid multiplications with 3+ digit factors
        int_mags = [1, 2, 3, 4, 5, 6, 7, 8]
        sqfree_rads = [2, 3, 5, 6, 7, 10, 11, 13, 14, 15, 17, 19, 21, 22, 23]

        def make_coord(use_rad):
            sgn = rng.choice([-1, 1])
            sign_prefix = "-" if sgn < 0 else ""
            if not use_rad:
                m = rng.choice(int_mags)
                return {
                    "sign": sgn,
                    "sq": Integer(m * m),
                    "val": float(sgn * m),
                    "tex": f"{sign_prefix}{m}",
                    "svg": f"{sign_prefix}{m}",
                }
            d = rng.choice(sqfree_rads)
            return {
                "sign": sgn,
                "sq": Integer(d),
                "val": float(sgn) * math.sqrt(float(d)),
                "tex": rf"{sign_prefix}\sqrt{{{d}}}",
                "svg": f"{sign_prefix}\u221a{d}",
            }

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

        # Select (x, y) such that r and rationalized denominators stay manageable (no factors >= 100)
        x_obj = make_coord(False)
        y_obj = make_coord(False)
        for _ in range(300):
            coord_mode = rng.choice(["both_int", "one_rad", "both_rad"])
            if coord_mode == "both_int":
                cand_x = make_coord(False)
                cand_y = make_coord(False)
            elif coord_mode == "one_rad":
                if rng.choice([True, False]):
                    cand_x = make_coord(True)
                    cand_y = make_coord(False)
                else:
                    cand_x = make_coord(False)
                    cand_y = make_coord(True)
            else:
                cand_x = make_coord(True)
                cand_y = make_coord(True)

            c_r_sq = cand_x["sq"] + cand_y["sq"]
            c_r_out, c_r_in = split_rad(c_r_sq)
            c_x_out, c_x_in = split_rad(cand_x["sq"])
            c_y_out, c_y_in = split_rad(cand_y["sq"])

            # Check key numbers that appear when simplifying and rationalizing denominators
            check_nums = [
                cand_x["sq"],
                cand_y["sq"],
                c_r_sq,
                c_r_out,
                c_r_in,
                c_x_out,
                c_x_in,
                c_y_out,
                c_y_in,
                c_r_out * c_r_in,
                c_x_out * c_x_in,
                c_y_out * c_y_in,
                c_x_in * c_r_in,
                c_y_in * c_r_in,
                c_x_in * c_y_in,
            ]
            if all_factors_at_most_two_digits(check_nums):
                x_obj, y_obj = cand_x, cand_y
                break

        x_sq = x_obj["sq"]
        y_sq = y_obj["sq"]
        r_sq = x_sq + y_sq

        r_out, r_in = split_rad(r_sq)
        r_simp_chain = " = ".join(explicit_rad_steps(1, r_sq))
        r_steps_tex = (
            rf"r = \sqrt{{x^2 + y^2}} = \sqrt{{\left({x_obj['tex']}\right)^2 + \left({y_obj['tex']}\right)^2}} "
            rf"= \sqrt{{{x_sq} + {y_sq}}} = {r_simp_chain}"
        )

        def build_trig_eval(def_tex, num_sign, num_coeff, num_rad, den_sign, den_coeff, den_rad):
            num_coeff = Integer(num_coeff)
            num_rad = Integer(num_rad)
            den_coeff = Integer(den_coeff)
            den_rad = Integer(den_rad)

            total_sign = num_sign * den_sign
            s_str = "-" if total_sign < 0 else ""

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
                    num_rad = rem_n_rad
                    den_rad = rem_d_rad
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
                    rat_num_coeff = num_coeff
                    rat_num_rad = den_rad
                    add_step(rf"{s_str}\frac{{{fmt_term(rat_num_coeff, rat_num_rad)}}}{{{rat_den}}}")
                else:
                    prod_in = num_rad * den_rad
                    prod_steps = explicit_rad_steps(num_coeff, prod_in)
                    for p_str in prod_steps:
                        add_step(rf"{s_str}\frac{{{p_str}}}{{{rat_den}}}")
                    p_out, p_in = split_rad(prod_in)
                    rat_num_coeff = num_coeff * p_out
                    rat_num_rad = p_in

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
            "sin": (
                r"\sin\theta",
                r"\sin\theta = \frac{y}{r}",
                (y_obj["sign"], y_coeff, y_rad),
                (1, r_out, r_in),
            ),
            "cos": (
                r"\cos\theta",
                r"\cos\theta = \frac{x}{r}",
                (x_obj["sign"], x_coeff, x_rad),
                (1, r_out, r_in),
            ),
            "tan": (
                r"\tan\theta",
                r"\tan\theta = \frac{y}{x}",
                (y_obj["sign"], y_coeff, y_rad),
                (x_obj["sign"], x_coeff, x_rad),
            ),
            "csc": (
                r"\csc\theta",
                r"\csc\theta = \frac{r}{y}",
                (1, r_out, r_in),
                (y_obj["sign"], y_coeff, y_rad),
            ),
            "sec": (
                r"\sec\theta",
                r"\sec\theta = \frac{r}{x}",
                (1, r_out, r_in),
                (x_obj["sign"], x_coeff, x_rad),
            ),
            "cot": (
                r"\cot\theta",
                r"\cot\theta = \frac{x}{y}",
                (x_obj["sign"], x_coeff, x_rad),
                (y_obj["sign"], y_coeff, y_rad),
            ),
        }

        chosen_keys = rng.sample(list(trig_specs.keys()), 2)
        trig1_prompt = trig_specs[chosen_keys[0]][0]
        trig2_prompt = trig_specs[chosen_keys[1]][0]

        trig_eval_lines = []
        for k in chosen_keys:
            _, def_tex, num_tuple, den_tuple = trig_specs[k]
            trig_eval_lines.append(
                build_trig_eval(
                    def_tex,
                    num_tuple[0], num_tuple[1], num_tuple[2],
                    den_tuple[0], den_tuple[1], den_tuple[2],
                )
            )

        seed_id = rng.randint(100000, 999999)
        os.makedirs("assets", exist_ok=True)
        rel_img_path = f"assets/point_angle_{seed_id}.svg"

        size = 280
        cx, cy = size / 2.0, size / 2.0
        scale = 11.5
        axis_half = 122.0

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

        xv = x_obj["val"]
        yv = y_obj["val"]
        px = cx + xv * scale
        py = cy - yv * scale

        theta_pos = math.atan2(yv, xv)
        if theta_pos <= 0:
            theta_pos += 2.0 * math.pi

        dist_pt = math.hypot(xv, yv)
        ray_units = min(10.2, max(dist_pt + 1.4, 7.5))
        term_x = cx + ray_units * scale * math.cos(theta_pos)
        term_y = cy - ray_units * scale * math.sin(theta_pos)
        init_x = cx + 10.2 * scale
        init_y = cy

        arc_r = 26.0
        arc_steps = max(48, int(theta_pos / (math.pi / 36)))
        arc_pts = []
        for k in range(arc_steps + 1):
            t_val = (k / arc_steps) * theta_pos
            ax = cx + arc_r * math.cos(t_val)
            ay = cy - arc_r * math.sin(t_val)
            arc_pts.append(f"{ax:.2f},{ay:.2f}")

        arc_end_x, arc_end_y = [float(v) for v in arc_pts[-1].split(",")]
        arc_prev_x, arc_prev_y = [float(v) for v in arc_pts[-2].split(",")]
        arc_arrow = arrowhead_polygon(arc_prev_x, arc_prev_y, arc_end_x, arc_end_y, "#2563eb", length=7.5, spread=0.45)

        init_arrow = arrowhead_polygon(cx, cy, init_x, init_y, "#dc2626")
        term_arrow = arrowhead_polygon(cx, cy, term_x, term_y, "#dc2626")

        x_tick_y1 = cy - 4.5
        x_tick_y2 = cy + 4.5
        x_label_y = cy + 16.0 if yv >= 0 else cy - 8.0

        y_tick_x1 = cx - 4.5
        y_tick_x2 = cx + 4.5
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

        outtro_lines = [
            "<outtro>",
            rf'    <p><image source="{rel_img_path}"/></p>',
            rf"    <p><m>{r_steps_tex}</m></p>",
        ]
        for line in trig_eval_lines:
            outtro_lines.append(rf"    <p><m>{line}</m></p>")
        outtro_lines.append("</outtro>")

        return {
            "point_tex": point_tex,
            "trig1": trig1_prompt,
            "trig2": trig2_prompt,
            "outtro": "\n".join(outtro_lines),
        }