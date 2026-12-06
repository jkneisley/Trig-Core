from sage.all import *
import random


class Generator(BaseGenerator):
    def data(self):
        def is_perfect_square(n):
            n = Integer(n)
            if n < 0:
                return False
            r = n.isqrt()
            return r * r == n

        def fmt_raw_rad(D):
            D = Integer(D)
            if is_perfect_square(D):
                return str(D.isqrt())
            return rf"\sqrt{{{D}}}"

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

        def build_ratio_chain(num_D, den_D):
            num_D = Integer(num_D)
            den_D = Integer(den_D)

            raw_num_tex = fmt_raw_rad(num_D)
            raw_den_tex = fmt_raw_rad(den_D)
            steps = [rf"\frac{{{raw_num_tex}}}{{{raw_den_tex}}}"]

            def add_step(s):
                if s and s != steps[-1]:
                    steps.append(s)

            # Cancel common radical factors first when both sides are non-square radicands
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

            # Simplify remaining radicals in numerator and denominator individually
            n_exp = explicit_rad_steps(1, num_D)
            d_exp = explicit_rad_steps(1, den_D)
            max_len = max(len(n_exp), len(d_exp))
            for idx in range(1, max_len):
                n_str = n_exp[min(idx, len(n_exp) - 1)]
                d_str = d_exp[min(idx, len(d_exp) - 1)]
                add_step(rf"\frac{{{n_str}}}{{{d_str}}}")

            n_out, n_in = split_rad(num_D)
            d_out, d_in = split_rad(den_D)

            # Reduce common integer coefficients before rationalizing
            g1 = gcd(n_out, d_out)
            n_out //= g1
            d_out //= g1

            if d_out == 1 and d_in == 1:
                add_step(fmt_term(n_out, n_in))
                return " = ".join(steps)

            cur_num = fmt_term(n_out, n_in)
            cur_den = fmt_term(d_out, d_in)
            add_step(rf"\frac{{{cur_num}}}{{{cur_den}}}")

            # Rationalize denominator if a radical remains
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

        mode = random.choice(["triple", "small_int", "unsimp_rad", "mixed"])

        if mode == "triple":
            triples = [
                (3, 4, 5),
                (4, 3, 5),
                (5, 12, 13),
                (12, 5, 13),
                (8, 15, 17),
                (15, 8, 17),
                (7, 24, 25),
                (24, 7, 25),
                (6, 8, 10),
                (8, 6, 10),
            ]
            a_val, b_val, c_val = random.choice(triples)
            a_D, b_D, c_D = Integer(a_val**2), Integer(b_val**2), Integer(c_val**2)

        elif mode == "small_int":
            a_D, b_D, c_D = Integer(9), Integer(16), Integer(25)
            for _ in range(200):
                missing_temp = random.choice(["a", "b", "c"])
                if missing_temp == "c":
                    a_val = random.randint(1, 7)
                    b_val = random.randint(1, 7)
                    c_sq = a_val**2 + b_val**2
                    if not is_perfect_square(c_sq):
                        a_D, b_D, c_D = Integer(a_val**2), Integer(b_val**2), Integer(c_sq)
                        break
                elif missing_temp == "b":
                    a_val = random.randint(1, 6)
                    c_val = random.randint(a_val + 1, 7)
                    b_sq = c_val**2 - a_val**2
                    if not is_perfect_square(b_sq):
                        a_D, b_D, c_D = Integer(a_val**2), Integer(b_sq), Integer(c_val**2)
                        break
                else:
                    b_val = random.randint(1, 6)
                    c_val = random.randint(b_val + 1, 7)
                    a_sq = c_val**2 - b_val**2
                    if not is_perfect_square(a_sq):
                        a_D, b_D, c_D = Integer(a_sq), Integer(b_val**2), Integer(c_val**2)
                        break

        elif mode == "unsimp_rad":
            unsimp_pool = [8, 12, 18, 20, 24, 27, 28, 32]
            clean_pool = [2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 16, 18, 20, 24, 25, 27, 28, 32, 36, 40, 45, 48, 50]
            a_D, b_D, c_D = Integer(12), Integer(20), Integer(32)
            for _ in range(200):
                cand_a = Integer(random.choice(unsimp_pool))
                cand_b = Integer(random.choice(clean_pool))
                if cand_a == cand_b and random.random() < 0.5:
                    continue
                cand_c = cand_a + cand_b
                if cand_c <= 54:
                    if random.random() < 0.5:
                        a_D, b_D, c_D = cand_b, cand_a, cand_c
                    else:
                        a_D, b_D, c_D = cand_a, cand_b, cand_c
                    break

        else:
            whole_pool = [1, 2, 3, 4, 5, 6, 7]
            rad_pool = [8, 12, 18, 20, 24, 27, 28, 32]
            a_D, b_D, c_D = Integer(4), Integer(12), Integer(16)
            for _ in range(200):
                subcase = random.choice(["legs_to_hyp", "leg_hyp_to_leg"])
                w = Integer(random.choice(whole_pool))
                r_D = Integer(random.choice(rad_pool))
                w_D = w**2
                if subcase == "legs_to_hyp":
                    cand_c = w_D + r_D
                    if cand_c <= 64 and not is_perfect_square(cand_c):
                        if random.random() < 0.5:
                            a_D, b_D, c_D = w_D, r_D, cand_c
                        else:
                            a_D, b_D, c_D = r_D, w_D, cand_c
                        break
                else:
                    if r_D > w_D and (r_D - w_D) <= 45 and not is_perfect_square(r_D - w_D):
                        other_D = r_D - w_D
                        if random.random() < 0.5:
                            a_D, b_D, c_D = w_D, other_D, r_D
                        else:
                            a_D, b_D, c_D = other_D, w_D, r_D
                        break
                    elif (w_D + r_D) <= 64 and not is_perfect_square(w_D + r_D):
                        cand_c = w_D + r_D
                        if random.random() < 0.5:
                            a_D, b_D, c_D = w_D, r_D, cand_c
                        else:
                            a_D, b_D, c_D = r_D, w_D, cand_c
                        break

        missing = random.choice(["a", "b", "c"])

        a_prompt = fmt_raw_rad(a_D)
        b_prompt = fmt_raw_rad(b_D)
        c_prompt = fmt_raw_rad(c_D)

        if missing == "c":
            given_desc = rf"<m>a = {a_prompt}</m> and <m>b = {b_prompt}</m>"
            pyth_steps = [
                r"a^2 + b^2 = c^2",
                rf"\left({a_prompt}\right)^2 + \left({b_prompt}\right)^2 = c^2",
                rf"{a_D} + {b_D} = c^2",
                rf"c^2 = {c_D}",
                "c = " + " = ".join(explicit_rad_steps(1, c_D)),
            ]

        elif missing == "b":
            given_desc = rf"<m>a = {a_prompt}</m> and <m>c = {c_prompt}</m>"
            pyth_steps = [
                r"a^2 + b^2 = c^2",
                rf"\left({a_prompt}\right)^2 + b^2 = \left({c_prompt}\right)^2",
                rf"{a_D} + b^2 = {c_D}",
                rf"b^2 = {c_D} - {a_D}",
                rf"b^2 = {b_D}",
                "b = " + " = ".join(explicit_rad_steps(1, b_D)),
            ]

        else:
            given_desc = rf"<m>b = {b_prompt}</m> and <m>c = {c_prompt}</m>"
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

        outtro_parts = ["<outtro>"]
        for step in pyth_steps:
            outtro_parts.append(rf"    <p><m>{step}</m></p>")
        for line in trig_lines:
            outtro_parts.append(rf"    <p><m>{line}</m></p>")
        outtro_parts.append("</outtro>")

        return {
            "given_desc": given_desc,
            "outtro": "\n".join(outtro_parts),
        }