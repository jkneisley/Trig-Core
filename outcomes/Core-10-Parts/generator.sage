from sage.all import *
import random


class Generator(BaseGenerator):
    def data(self):
        word_bank = [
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
            "squid",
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

        short_funny_words = [w for w in word_bank if len(w) <= 6]
        w1, w2, w3, w4 = random.sample(short_funny_words, 4)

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

        func_tex, is_inverse, base_trig = random.choice(functions)

        # For direct trig: ratio is frac_12, angle is frac_34
        # For inverse trig: ratio is frac_12, angle is frac_34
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

        if random.choice([True, False]):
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

        mode = random.choice(["triangle", "coordinate"])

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

        random.shuffle(items)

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
            outtro_lines.append(
                f"  <p><m>{label_tex}{val_tex}</m></p>"
            )

        outtro_lines.append("</outtro>")

        return {
            "prompt_html": "\n".join(prompt_lines),
            "outtro": "\n".join(outtro_lines),
        }