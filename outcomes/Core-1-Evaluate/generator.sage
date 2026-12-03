class Generator(BaseGenerator):
    def data(self):
        import random
        
        # Key angles on the unit circle in terms of pi
        # Store as (numerator, denominator) for formatting
        radian_angle_fractions = [
            (1, 6), (1, 4), (1, 3), (1, 2), 
            (2, 3), (3, 4), (5, 6), (1, 1), 
            (7, 6), (5, 4), (4, 3), (3, 2), (5, 3), (7, 4), (11, 6)
        ]
        
        degree_angles = [0, 30, 45, 60, 90, 120, 135, 150, 180, 210, 225, 240, 270, 300, 315, 330]
        
        trig_functions = [sin, cos, tan, cot, sec, csc]
        trig_names = ["sin", "cos", "tan", "cot", "sec", "csc"]
        
        # Helper function to generate a single problem
        def generate_problem(use_degrees):
            # Pick random trig function
            func_index = random.randint(0, 5)
            trig_func = trig_functions[func_index]
            trig_name = trig_names[func_index]
            
            if use_degrees:
                angle_deg = random.choice(degree_angles)
                angle_rad = angle_deg * pi / 180
                # Format: \sin(300^{\circ})
                problem_str = trig_name + "(" + str(angle_deg) + "^{\\circ})"
                problem_str = problem_str.replace(trig_name, "\u005c" + trig_name, 1)
            else:
                # Use fraction format for radians
                num, denom = random.choice(radian_angle_fractions)
                angle_rad = num * pi / denom
                # Format: \sin(\frac{3\pi}{4})
                if num == 0:
                    angle_str = "0"
                elif num == 1 and denom == 1:
                    angle_str = "\\pi"
                elif denom == 1:
                    angle_str = str(num) + "\\pi"
                elif num == 1:
                    angle_str = "\\frac{\\pi}{" + str(denom) + "}"
                else:
                    angle_str = "\\frac{" + str(num) + "\\pi}{" + str(denom) + "}"
                
                problem_str = trig_name + "(" + angle_str + ")"
                problem_str = problem_str.replace(trig_name, "\u005c" + trig_name, 1)
            
            # Compute the answer
            answer = trig_func(angle_rad)
            answer_str = str(answer)
            
            # Check if answer is Infinity or NaN (undefined)
            is_text_answer = False
            if "Infinity" in answer_str or "NaN" in answer_str:
                answer_str = "undefined"
                is_text_answer = True
            else:
                # Simplify the answer
                answer_simplified = simplify(answer)
                answer_str = str(answer_simplified)
                
                # Convert to LaTeX format with proper fractions and sqrt
                # Handle expressions like: a/b*sqrt(c), sqrt(c)/d, a/b, etc.
                if "*sqrt" in answer_str and "/" in answer_str:
                    # Pattern: a/b*sqrt(c) -> \frac{a\sqrt{c}}{b} or just \frac{\sqrt{c}}{b} if a=1
                    parts = answer_str.split("*")
                    if len(parts) == 2 and "/" in parts[0] and "sqrt" in parts[1]:
                        frac_part = parts[0]  # "a/b" or "-a/b"
                        sqrt_part = parts[1]  # "sqrt(c)"
                        # Extract the numerator and denominator
                        if "/" in frac_part:
                            frac_parts = frac_part.split("/")
                            if len(frac_parts) == 2:
                                numerator = frac_parts[0]  # a or -a
                                denominator = frac_parts[1]  # b
                                # Convert sqrt(c) to \sqrt{c}
                                sqrt_latex = sqrt_part.replace("sqrt(", "\\sqrt{").replace(")", "}")
                                # If numerator is 1 or -1, omit it; otherwise include it
                                if numerator in ("1", "-1"):
                                    if numerator == "-1":
                                        answer_str = "-\\frac{" + sqrt_latex + "}{" + denominator + "}"
                                    else:
                                        answer_str = "\\frac{" + sqrt_latex + "}{" + denominator + "}"
                                else:
                                    answer_str = "\\frac{" + numerator + sqrt_latex + "}{" + denominator + "}"
                elif "/" in answer_str and not "sqrt" in answer_str:
                    # Pattern: a/b -> \frac{a}{b}
                    frac_parts = answer_str.split("/")
                    if len(frac_parts) == 2:
                        answer_str = "\\frac{" + frac_parts[0] + "}{" + frac_parts[1] + "}"
                elif "sqrt" in answer_str:
                    # Pattern: sqrt(c) or -sqrt(c) -> wrap in proper LaTeX
                    answer_str = answer_str.replace("sqrt(", "\\sqrt{").replace(")", "}")
            
            return {
                "problem": problem_str,
                "answer": answer_str,
                "isTextAnswer": is_text_answer,
            }
        
        # Generate 3 degree problems and 3 radian problems
        problems_list = []
        for _ in range(3):
            problems_list.append(generate_problem(use_degrees=True))
        for _ in range(3):
            problems_list.append(generate_problem(use_degrees=False))
        
        # Shuffle to mix degrees and radians
        random.shuffle(problems_list)
        
        # Build complete HTML content with ol tags
        problem_items = []
        answer_items = []
        
        for prob in problems_list:
            problem_items.append(f"            <li><m>{prob['problem']}</m></li>")
            
            if prob['isTextAnswer']:
                answer_items.append(f"            <li><p>{prob['answer']}</p></li>")
            else:
                answer_items.append(f"            <li><m mode=\"display\">{prob['answer']}</m></li>")
        
        problem_content = "<ol>\n" + "\n".join(problem_items) + "\n        </ol>"
        answer_content = "<ol>\n" + "\n".join(answer_items) + "\n        </ol>"
        
        return {
            "problem_content": problem_content,
            "answer_content": answer_content
        }


