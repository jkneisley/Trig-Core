# Template CheckIt Bank

# ⚠️ Immediate Action Required!

## Chrome Update Compatibility Fix

Chrome's recent updates broke some features in the CheckIt viewer. A fix has been released in checkit-dashboard version 0.2.10 that uses an XSLT polyfill to restore functionality.

**To apply the fix on your local machine:**

1. Ensure your `requirements.txt` file contains:
   ```
   checkit-dashboard == 0.2.10
   ```

2. Install the updated dependencies:
   ```bash
   python3 -m pip install -r requirements.txt
   ```
   (or `pip install -r requirements.txt` on some systems)

3. Rebuild your bank viewer:
   ```bash
   python3 -m checkit viewer
   ```

4. Push the updated `docs/` directory to GitHub to deploy the fixed viewer.

If you have already-generated seeds, you do **not** need to regenerate them—only the viewer needs to be rebuilt.

Source: https://clontz.org/blog/2026/12/03/checkit-bug/

---

## Usage

- Click "Use this template" to create a new repository.
- On the new repository, click "Code" and select the "Codespaces" tab.
  Then click "Create codespace on main".
- After it finishes "Setting up remote connection",
  you should be good to go once the following message displays
  in a terminal:

```
devcontainer process exited with exit code 0
Finished configuring codespace.
```

- Open a new terminal and run `sage --python -m checkit --help` for options.

## Previewing bank

Quick instructions:

```
sage --python -m checkit generate -r -o # add -i to get images (slow)
sage --python -m checkit viewer
sage --python -m http.server 8000 -d docs --bind 0.0.0.0
```

Note: `checkit viewer` builds files in `docs/` but does not start a web server.
You must serve `docs/` over HTTP.

This regenerates a particular outcome:

sage --python scripts/checkit_generate.py -r -o outcome_slug_from_bank_xml

Example:

sage --python scripts/checkit_generate.py -r -o Composition_Algebraic_Half_Angle

If the viewer looks blank:

1. Ensure data is generated for all outcomes: `sage --python scripts/checkit_generate.py -r -o ALL`
2. Rebuild viewer files: `sage --python -m checkit viewer`
3. Start server: `sage --python -m http.server 8000 -d docs --bind 0.0.0.0`
4. Open forwarded port 8000 and hard refresh the page.

If you open forwarded port 8000 before starting the server, Codespaces will return HTTP 502.

## Creating Generators for CheckIt Assessments

When creating new `generator.sage` and `template.xml` files for CheckIt outcomes, refer to the **CheckIt Generator Guidelines**:

📖 **[CheckIt Generator & Template Guidelines](https://github.com/settings/copilot/memory)** (User Memory)

This comprehensive guide covers:
- LaTeX formatting for stacked fractions and square roots
- Handling fractional π values (e.g., 7π/6)
- Rationalizing denominators
- Parsing Sage output and converting to proper LaTeX
- Template structure with proper `<m>` tags
- Complete checklist and common mistakes

**Use this reference for any CheckIt bank you create**, whether in this project or another repository.

## About CheckIt

Learn more at <https://github.com/StevenClontz/checkit>
and <https://github.com/StevenClontz/checkit/wiki>.
