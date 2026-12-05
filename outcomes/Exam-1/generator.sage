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

        def is_zero_val(sym_val):
            s_val = safe_simplify(sym_val)
            try:
                if bool(s_val == 0):
                    return True
            except Exception:
                pass
            try:
                if abs(float(s_val.n())) < 1e-12:
                    return True
            except Exception:
                pass
            return False

        def format_pi_numerator(val):
            sym = safe_simplify(val)
            if is_zero_val(sym):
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
            if expr is None:
                return None
            sym = safe_simplify(expr)
            if is_zero_val(sym):
                return "0"

            try:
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

                if num_tex is None or den_tex is None:
                    return None
                if str(num_tex).strip().lower() in ("", "none", "undefined"):
                    return None
                if str(den_tex).strip().lower() in ("", "none", "undefined"):
                    return None

                if num_tex.startswith(r"1\sqrt"):
                    num_tex = num_tex[1:]
                elif num_tex.startswith(r"1 \cdot \sqrt"):
                    num_tex = num_tex.replace(r"1 \cdot ", "", 1)

                if den == 1:
                    out_str = rf"{sign}{num_tex}"
                else:
                    out_str = rf"{sign}\frac{{{num_tex}}}{{{den_tex}}}"

                if out_str.strip().lower() in ("", "none", "undefined"):
                    return None
                return out_str
            except Exception:
                return None

        def eval_trig_exact(func_name, angle_rad):
            s = safe_simplify(sin(angle_rad))
            c = safe_simplify(cos(angle_rad))

            if func_name == "sin":
                val_tex = format_exact_value(s)
                return (val_tex is not None), val_tex
            if func_name == "cos":
                val_tex = format_exact_value(c)
                return (val_tex is not None), val_tex
            if func_name == "tan":
                if is_zero_val(c):
                    return False, None
                val_tex = format_exact_value(s / c)
                return (val_tex is not None), val_tex
            if func_name == "cot":
                if is_zero_val(s):
                    return False, None
                val_tex = format_exact_value(c / s)
                return (val_tex is not None), val_tex
            if func_name == "sec":
                if is_zero_val(c):
                    return False, None
                val_tex = format_exact_value(1 / c)
                return (val_tex is not None), val_tex
            if func_name == "csc":
                if is_zero_val(s):
                    return False, None
                val_tex = format_exact_value(1 / s)
                return (val_tex is not None), val_tex
            return False, None

        def pick_functions():
            while True:
                chosen = [random.choice(trig_funcs) for _ in range(6)]
                if len(set(chosen)) >= 3:
                    return chosen

        def build_core_1():
            chosen_funcs = pick_functions()
            chosen_degs = [random.choice(deg_key_angles) for _ in range(3)]
            chosen_rads = [random.choice(rad_key_angles) for _ in range(3)]

            labels = ["a", "b", "c", "d", "e", "f"]
            body_lines = [
                "<p>Evaluate each of the following trigonometric expressions exactly without a calculator.</p>"
            ]
            outtro_lines = ["<outtro>"]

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

                body_lines.append(rf"    <p><m>({label})\quad {expr_tex}</m></p>")

                is_defined, ans_tex = eval_trig_exact(fn, rad_val)
                out_expr_tex = rf"\{fn}\left({angle_out_tex}\right)"
                if is_defined and ans_tex:
                    outtro_lines.append(
                        rf"    <p><m>({label})\quad {out_expr_tex} = {ans_tex}</m></p>"
                    )
                else:
                    outtro_lines.append(
                        rf"    <p><m>({label})\quad {out_expr_tex}\text{{ is undefined}}</m></p>"
                    )

            outtro_lines.append("</outtro>")
            return {
                "question_body": "\n".join(body_lines),
                "outtro": "\n".join(outtro_lines),
            }

        def build_core_9():
            chosen_funcs = pick_functions()
            labels = ["a", "b", "c", "d", "e", "f"]
            body_lines = [
                "<p>Find all exact solutions <m>\\theta</m> for each equation. Give your answers in degrees on <m>0^\\circ \\le \\theta &lt; 360^\\circ</m> for parts (a)–(c), and in radians on <m>0 \\le \\theta &lt; 2\\pi</m> for parts (d)–(f).</p>"
            ]
            outtro_lines = ["<outtro>"]

            for i in range(6):
                label = labels[i]
                fn = chosen_funcs[i]

                if i < 3:
                    target_deg = random.choice(deg_key_angles)
                    target_rad = safe_simplify(SR(target_deg) * pi / SR(180))
                    target_defined, target_val_tex = eval_trig_exact(fn, target_rad)

                    if target_defined and target_val_tex:
                        sol_degs = []
                        for d in deg_key_angles:
                            r_ang = safe_simplify(SR(d) * pi / SR(180))
                            ok, v_tex = eval_trig_exact(fn, r_ang)
                            if ok and v_tex == target_val_tex:
                                sol_degs.append(rf"{d}^\circ")
                        prompt_tex = rf"\{fn}\theta = {target_val_tex}"
                    else:
                        sol_degs = []
                        for d in deg_key_angles:
                            r_ang = safe_simplify(SR(d) * pi / SR(180))
                            ok, _ = eval_trig_exact(fn, r_ang)
                            if not ok:
                                sol_degs.append(rf"{d}^\circ")
                        prompt_tex = rf"\{fn}\theta\text{{ is undefined}}"

                    sols_tex = r",\ ".join(sol_degs)
                else:
                    target_rad, _ = random.choice(rad_key_angles)
                    target_defined, target_val_tex = eval_trig_exact(fn, target_rad)

                    if target_defined and target_val_tex:
                        sol_rads = []
                        for r_ang, _ in rad_key_angles:
                            ok, v_tex = eval_trig_exact(fn, r_ang)
                            if ok and v_tex == target_val_tex:
                                sol_rads.append(format_pi_numerator(r_ang))
                        prompt_tex = rf"\{fn}\theta = {target_val_tex}"
                    else:
                        sol_rads = []
                        for r_ang, _ in rad_key_angles:
                            ok, _ = eval_trig_exact(fn, r_ang)
                            if not ok:
                                sol_rads.append(format_pi_numerator(r_ang))
                        prompt_tex = rf"\{fn}\theta\text{{ is undefined}}"

                    sols_tex = r",\ ".join(sol_rads)

                body_lines.append(rf"    <p><m>({label})\quad {prompt_tex}</m></p>")
                outtro_lines.append(
                    rf"    <p><m>({label})\quad \theta = {sols_tex}</m></p>"
                )

            outtro_lines.append("</outtro>")
            return {
                "question_body": "\n".join(body_lines),
                "outtro": "\n".join(outtro_lines),
            }

        selected_variant = random.choice(["Core-1", "Core-9"])
        if selected_variant == "Core-1":
            return build_core_1()
        return build_core_9()