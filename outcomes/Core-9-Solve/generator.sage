from sage.all import *
import random


class Generator(BaseGenerator):
    def data(self):
        trig_funcs = ["sin", "cos", "tan", "cot", "sec", "csc"]

        deg_key_angles = [
            0, 30, 45, 60, 90, 120, 135, 150,
            180, 210, 225, 240, 270, 300, 315, 330
        ]

        rad_key_angles = [
            (0, "0"),
            (pi / 6, r"\frac{\pi}{6}"),
            (pi / 4, r"\frac{\pi}{4}"),
            (pi / 3, r"\frac{\pi}{3}"),
            (pi / 2, r"\frac{\pi}{2}"),
            (2 * pi / 3, r"\frac{2\pi}{3}"),
            (3 * pi / 4, r"\frac{3\pi}{4}"),
            (5 * pi / 6, r"\frac{5\pi}{6}"),
            (pi, r"\pi"),
            (7 * pi / 6, r"\frac{7\pi}{6}"),
            (5 * pi / 4, r"\frac{5\pi}{4}"),
            (4 * pi / 3, r"\frac{4\pi}{3}"),
            (3 * pi / 2, r"\frac{3\pi}{2}"),
            (5 * pi / 3, r"\frac{5\pi}{3}"),
            (7 * pi / 4, r"\frac{7\pi}{4}"),
            (11 * pi / 6, r"\frac{11\pi}{6}"),
        ]

        def safe_simplify(expr):
            sym = SR(expr)
            if hasattr(sym, "simplify_full"):
                return sym.simplify_full()
            return sym

        def format_pi_numerator(val):
            sym = safe_simplify(val)
            if sym == 0:
                return "0"
            frac = safe_simplify(sym / pi)
            try:
                q = Rational(frac)
                num = q.numerator()
                den = q.denominator()
                sign = "-" if num < 0 else ""
                abs_num = abs(num)
                pi_part = r"\pi" if abs_num == 1 else rf"{abs_num}\pi"
                if den == 1:
                    return rf"{sign}{pi_part}"
                return rf"{sign}\frac{{{pi_part}}}{{{den}}}"
            except TypeError:
                return latex(sym)

        def format_exact_value(expr):
            sym = safe_simplify(expr)
            if sym == 0:
                return "0"

            den = safe_simplify(sym.denominator())
            if den != 1 and "sqrt" in str(den):
                sym = safe_simplify(sym * den / den)
                den = safe_simplify(sym.denominator())

            num = safe_simplify(sym.numerator())

            is_neg = False
            try:
                if bool(num < 0):
                    is_neg = True
                    num = safe_simplify(-num)
            except TypeError:
                num_tex_raw = latex(num)
                if num_tex_raw.startswith("-"):
                    is_neg = True
                    num = safe_simplify(-num)

            sign = "-" if is_neg else ""

            num_sub = safe_simplify(num)
            if num_sub.denominator() != 1:
                den = safe_simplify(den * num_sub.denominator())
                num_sub = safe_simplify(num_sub.numerator())

            num_tex = latex(num_sub)
            den_tex = latex(den)

            if num_tex.startswith(r"1\sqrt"):
                num_tex = num_tex[1:]
            elif num_tex.startswith(r"1 \cdot \sqrt"):
                num_tex = num_tex.replace(r"1 \cdot ", "", 1)

            if den == 1:
                return rf"{sign}{num_tex}"
            return rf"{sign}\frac{{{num_tex}}}{{{den_tex}}}"

        def eval_trig_exact(func_name, angle_rad):
            s = safe_simplify(sin(angle_rad))
            c = safe_simplify(cos(angle_rad))

            if func_name == "sin":
                return True, format_exact_value(s)
            if func_name == "cos":
                return True, format_exact_value(c)
            if func_name == "tan":
                if c == 0:
                    return False, None
                return True, format_exact_value(s / c)
            if func_name == "cot":
                if s == 0:
                    return False, None
                return True, format_exact_value(c / s)
            if func_name == "sec":
                if c == 0:
                    return False, None
                return True, format_exact_value(1 / c)
            if func_name == "csc":
                if s == 0:
                    return False, None
                return True, format_exact_value(1 / s)

        while True:
            chosen_funcs = [random.choice(trig_funcs) for _ in range(6)]
            if len(set(chosen_funcs)) >= 3:
                break

        labels = ["a", "b", "c", "d", "e", "f"]
        outtro_lines = ["<outtro>"]
        result_dict = {}

        for i in range(6):
            label = labels[i]
            fn = chosen_funcs[i]

            if i < 3:
                target_deg = random.choice(deg_key_angles)
                target_rad = safe_simplify(SR(target_deg) * pi / SR(180))
                _, target_val_tex = eval_trig_exact(fn, target_rad)

                sol_degs = []
                for d in deg_key_angles:
                    r_ang = safe_simplify(SR(d) * pi / SR(180))
                    ok, v_tex = eval_trig_exact(fn, r_ang)
                    if ok and v_tex == target_val_tex:
                        sol_degs.append(rf"{d}^\circ")

                eq_tex = rf"\{fn}\theta = {target_val_tex}"
                sols_tex = r",\ ".join(sol_degs)
                result_dict[f"eq_{label}"] = eq_tex
                outtro_lines.append(
                    rf"    <p><m>({label})\quad \theta = {sols_tex}</m></p>"
                )
            else:
                target_rad, _ = random.choice(rad_key_angles)
                _, target_val_tex = eval_trig_exact(fn, target_rad)

                sol_rads = []
                for r_ang, _ in rad_key_angles:
                    ok, v_tex = eval_trig_exact(fn, r_ang)
                    if ok and v_tex == target_val_tex:
                        sol_rads.append(format_pi_numerator(r_ang))

                eq_tex = rf"\{fn}\theta = {target_val_tex}"
                sols_tex = r",\ ".join(sol_rads)
                result_dict[f"eq_{label}"] = eq_tex
                outtro_lines.append(
                    rf"    <p><m>({label})\quad \theta = {sols_tex}</m></p>"
                )

        outtro_lines.append("</outtro>")
        result_dict["outtro"] = "\n".join(outtro_lines)

        return result_dict