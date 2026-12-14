from sage.all import *
from random import Random


class Generator(BaseGenerator):
    def data(self):
        rng = Random()

        def format_pi_frac(num, den):
            if num == 0:
                return "0"
            pi_num = r"\pi" if abs(num) == 1 else rf"{abs(num)}\pi"
            sign = "-" if num < 0 else ""
            if den == 1:
                return rf"{sign}{pi_num}"
            return rf"{sign}\frac{{{pi_num}}}{{{den}}}"

        # Clean, calculator-friendly angles: multiples of 30 deg (pi/6) and 45 deg (pi/4)
        # spanning [-360, 720] degrees, excluding 0.
        base_angles = set()
        for k in range(-12, 25):
            if k != 0:
                base_angles.add(30 * k)
        for k in range(-8, 17):
            if k != 0:
                base_angles.add(45 * k)

        angle_pool = sorted(base_angles)
        chosen_degs = rng.sample(angle_pool, 4)

        # Ensure at least one deg->rad and at least one rad->deg conversion
        num_deg_to_rad = rng.choice([1, 2, 3])
        directions = ["deg_to_rad"] * num_deg_to_rad + ["rad_to_deg"] * (4 - num_deg_to_rad)
        rng.shuffle(directions)

        labels = ["a", "b", "c", "d"]
        prompt_lines = [
            "<p>Convert each angle measure from degrees to radians or from radians to degrees, as appropriate. Give exact answers.</p>"
        ]
        outtro_lines = ["<outtro>"]

        for lbl, deg_val, direction in zip(labels, chosen_degs, directions):
            rad_rat = Rational((deg_val, 180))
            rad_tex = format_pi_frac(rad_rat.numerator(), rad_rat.denominator())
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

        return {
            "prompt_html": "\n".join(prompt_lines),
            "outtro": "\n".join(outtro_lines),
        }