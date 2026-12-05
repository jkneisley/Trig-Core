from sage.all import *
import random


class Generator(BaseGenerator):
    def data(self):
        trig_funcs = ["sin", "cos", "tan", "cot", "sec", "csc"]

        deg_angles = [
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

            # Rationalize denominator if denominator has a square root
            den = safe_simplify(sym.denominator())
            if den != 1 and "sqrt" in str(den):
                # Multiply top and bottom by conjugate/radical factor
                sym = safe_simplify(sym * den / den)
                den = safe_simplify(sym.denominator())

            num = safe_simplify(sym.numerator())

            # Handle negative sign cleanly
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

            # Combine product of rational factor and radical factor into single numerator
            # e.g., (1/2) * sqrt(3) -> num = sqrt(3)/2 -> numerator sqrt(3), denominator 2
            num_sub = safe_simplify(num)
            if num_sub.denominator() != 1:
                den = safe_simplify(den * num_sub.denominator())
                num_sub = safe_simplify(num_sub.numerator())

            num_tex = latex(num_sub)
            den_tex = latex(den)

            # Clean up leading "1" before \sqrt{...} if produced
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

        chosen_degs = [random.choice(deg_angles) for _ in range(3)]
        chosen_rads = [random.choice(rad_key_angles) for _ in range(3)]

        labels = ["a", "b", "c", "d", "e", "f"]
        outtro_lines = ["<outtro>"]
        result_dict = {}

        for i in range(6):
            label = labels[i]
            fn = chosen_funcs[i]

            if i < 3:
                deg_val = chosen_degs[i]
                rad_val = safe_simplify(SR(deg_val) * pi / SR(180))
                expr_tex = rf"\{fn}\left({deg_val}^\circ\right)"
                angle_out_tex = rf"{deg_val}^\circ"
            else:
                rad_val, rad_tex = chosen_rads[i - 3]
                expr_tex = rf"\{fn}\left({rad_tex}\right)"
                angle_out_tex = format_pi_numerator(rad_val)

            is_defined, ans_tex = eval_trig_exact(fn, rad_val)
            out_expr_tex = rf"\{fn}\left({angle_out_tex}\right)"
            result_dict[f"expr_{label}"] = expr_tex
            if is_defined:
                outtro_lines.append(
                    rf"    <p><m>({label})\quad {out_expr_tex} = {ans_tex}</m></p>"
                )
            else:
                outtro_lines.append(
                    rf"    <p><m>({label})\quad {out_expr_tex}\text{{ is undefined}}</m></p>"
                )

        outtro_lines.append("</outtro>")
        result_dict["outtro"] = "\n".join(outtro_lines)

        return result_dict