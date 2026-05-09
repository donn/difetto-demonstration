# SPDX-License-Identifier: Unlicense
from pathlib import Path
import yaml

target_cfg = Path("librelane/config.yaml").absolute()
design_dir = target_cfg.parent
target_macro = Path("final/spimemio").absolute()

final_dict = {}

final_dict["gds"] = ["dir::" + str(p.relative_to(design_dir, walk_up=True)) for p in (target_macro / "gds").glob("*")]
final_dict["vh"] = ["dir::" + str(p.relative_to(design_dir, walk_up=True)) for p in (target_macro / "vh").glob("*")]
final_dict["lef"] = ["dir::" + str(p.relative_to(design_dir, walk_up=True)) for p in (target_macro / "lef").glob("*")]
final_dict["lib"] = {}
for corner in (target_macro / "lib").glob("*"):
    final_dict["lib"][corner.stem] = ["dir::" + str(p.relative_to(design_dir, walk_up=True)) for p in (target_macro / "lib" / corner).glob("*")]

class PleaseJustIndent(yaml.Dumper):
    def increase_indent(self, flow=False, **kwargs):
        return super(PleaseJustIndent, self).increase_indent(flow, indentless=False)


print(yaml.dump({target_macro.stem: final_dict}, sort_keys=False, Dumper=PleaseJustIndent))
