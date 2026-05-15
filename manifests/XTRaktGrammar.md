# XTRakt EBNF

This document defines the **EBNF grammar** for the **XTRakt** specification language, along with explanations of each grammar section and how it maps to the extraction pipeline.

## 1. Goals of the grammar

The XTRakt grammar is designed to support:

- specification metadata
- source declarations
- preprocessing pipelines
- extractor definitions
- normalization rules
- linking rules
- record builders
- schema declarations
- emitter declarations
- extension integration
- validation settings

The grammar aims to be:

- human-readable
- line-insensitive except where strings matter
- easy to parse with recursive-descent or PEG parsers
- suitable for later compilation to an internal IR

---

## 2. Lexical conventions

Before the full grammar, these are the lexical assumptions.

### 2.1 Whitespace
Whitespace may appear freely between tokens except inside strings.

### 2.2 Comments
Two comment forms are supported:

```xtr
// line comment
/* block comment */
```

### 2.3 Identifiers
Identifiers are names for specs, entities, rules, fields, and types.

Examples:
- `x86_64_manual`
- `instruction_form`
- `link_forms_to_semantics`

### 2.4 Strings
Strings may be:
- double-quoted
- triple-quoted for multiline content

Examples:
```xtr
"name"
"""multi
line
text"""
```

### 2.5 Numbers
Integers and decimals are allowed.

### 2.6 Booleans
```xtr
true
false
```

---

## 3. Top-level structure

A XTRakt file starts with an `xtrakt` declaration and contains named sections.

### EBNF
```ebnf
document         = ws, "xtrakt", ws, version_decl, ws, "{", ws, spec_body, ws, "}", ws ;

version_decl     = string ;

spec_body        = { top_level_section, ws } ;

top_level_section
                 = meta_section
                 | sources_section
                 | preprocess_section
                 | extractors_section
                 | normalizers_section
                 | linkers_section
                 | record_builders_section
                 | schema_section
                 | validators_section
                 | emit_section
                 | extensions_section
                 ;
```

### Explanation
This defines the overall file shape. A valid XTRakt file looks like:

```xtr
xtrakt "0.1" {
  meta { ... }
  sources { ... }
  extractors { ... }
  schema { ... }
  emit { ... }
}
```

- `document` is the whole file.
- `version_decl` gives the language version.
- `spec_body` contains zero or more named sections.
- each section is optional grammatically, though semantics may require some of them.

---

## 4. Metadata section

The metadata section defines basic descriptive information.

### EBNF
```ebnf
meta_section     = "meta", ws, "{", ws, { meta_entry, ws }, "}" ;

meta_entry       = identifier, ws, ":", ws, literal, ws, ";" ;
```

### Explanation
This section stores descriptive values like:

```xtr
meta {
  name: "x86_64_manual";
  spec_version: "0.1";
  profile: "x86-64";
}
```

Each metadata entry is a simple key-value pair.

---

## 5. Sources section

The sources section defines input documents and how they are interpreted.

### EBNF
```ebnf
sources_section  = "sources", ws, "{", ws, { source_decl, ws }, "}" ;

source_decl      = "source", ws, identifier, ws, "{", ws, { source_field, ws }, "}" ;

source_field     = "kind", ws, ":", ws, identifier, ws, ";"
                 | "path", ws, ":", ws, string, ws, ";"
                 | "encoding", ws, ":", ws, string, ws, ";"
                 | "format", ws, ":", ws, identifier, ws, ";"
                 | "option", ws, identifier, ws, ":", ws, literal, ws, ";"
                 ;
```

### Explanation
This defines one or more inputs.

Example:

```xtr
sources {
  source main {
    kind: text;
    path: "SOURCE.txt";
    encoding: "utf-8";
    format: pdf_text;
  }
}
```

- `source main` gives the source an internal name.
- `kind` is a broad class like `text`, `html`, `xml`.
- `path` is the file or resource.
- `format` gives a more specific interpretation.
- `option` allows implementation-specific source settings.

---

## 6. Preprocess section

Preprocessing applies normalization steps before extraction.

### EBNF
```ebnf
preprocess_section
                 = "preprocess", ws, "{", ws, { preprocess_decl, ws }, "}" ;

preprocess_decl  = "use", ws, identifier, [ ws, "(", ws, [ argument_list ], ws, ")" ], ws, ";" ;
```

### Explanation
Example:

```xtr
preprocess {
  use normalize_whitespace;
  use collapse_soft_wraps;
  use preserve_tables;
}
```

This says: before structural extraction, apply these built-in preprocessors.

Arguments may be allowed later:

```xtr
use dedupe_headers_footers("manual-title");
```

---

## 7. Extractors section

Extractors define how structural content is captured into fragments.

### EBNF
```ebnf
extractors_section
                 = "extractors", ws, "{", ws, { extractor_decl, ws }, "}" ;

extractor_decl   = "extractor", ws, identifier, ws, ":", ws, extractor_kind, ws, "{", ws,
                   { extractor_field, ws }, "}" ;

extractor_kind   = identifier ;

extractor_field  = "from", ws, ":", ws, identifier, ws, ";"
                 | "pattern", ws, ":", ws, string, ws, ";"
                 | "title_pattern", ws, ":", ws, string, ws, ";"
                 | "labels", ws, ":", ws, list_literal, ws, ";"
                 | "emit", ws, ":", ws, identifier, ws, ";"
                 | "emit_by_label", ws, ":", ws, map_literal, ws, ";"
                 | "columns", ws, ":", ws, columns_block
                 | "where", ws, ":", ws, expression, ws, ";"
                 | "option", ws, identifier, ws, ":", ws, literal, ws, ";"
                 ;
```

### Explanation
This section declares extraction rules like:

```xtr
extractors {
  extractor summary_table: match_table {
    title_pattern: "Instruction Summary Table";
    emit: table_fragment;
  }

  extractor summary_rows: match_table_row {
    from: summary_table;
    columns: {
      opcode: required;
      instruction: required;
      description: optional;
    }
    emit: table_row_fragment;
  }
}
```

- `extractor summary_table` names the rule.
- `match_table` is the extractor kind.
- `from` references another extractor or source context.
- `emit` names the fragment type to produce.
- `columns` is used for structured table extraction.

---

## 8. Column blocks

Column blocks support table-oriented extraction.

### EBNF
```ebnf
columns_block    = "{", ws, { column_decl, ws }, "}" ;

column_decl      = identifier, ws, ":", ws, column_mode, ws, [ column_attrs ], ws, ";" ;

column_mode      = "required" | "optional" ;

column_attrs     = "(", ws, [ argument_list ], ws, ")" ;
```

### Explanation
Example:

```xtr
columns: {
  opcode: required;
  instruction: required(aliases: ["Instruction", "Mnemonic"]);
  description: optional;
}
```

This is important for x86-like manuals where rows must be matched by column names.

---

## 9. Normalizers section

Normalizers convert fragments into normalized semantic candidates.

### EBNF
```ebnf
normalizers_section
                 = "normalizers", ws, "{", ws, { normalizer_decl, ws }, "}" ;

normalizer_decl  = "normalizer", ws, identifier, ws, ":", ws, identifier, ws, "{", ws,
                   { normalizer_field, ws }, "}" ;

normalizer_field = "from", ws, ":", ws, identifier, ws, ";"
                 | "into", ws, ":", ws, identifier, ws, ";"
                 | "field_map", ws, ":", ws, map_literal, ws, ";"
                 | "where", ws, ":", ws, expression, ws, ";"
                 | "option", ws, identifier, ws, ":", ws, literal, ws, ";"
                 ;
```

### Explanation
Example:

```xtr
normalizers {
  normalizer row_to_form: promote_table_row_to_form_candidate {
    from: summary_rows;
    into: instruction_form_candidate;
    field_map: {
      mnemonic: "instruction",
      opcode: "opcode",
      description: "description"
    };
  }
}
```

This says: take rows from `summary_rows`, transform them, and produce instruction-form candidates.

---

## 10. Linkers section

Linkers merge related candidates and fragments.

### EBNF
```ebnf
linkers_section  = "linkers", ws, "{", ws, { linker_decl, ws }, "}" ;

linker_decl      = "linker", ws, identifier, ws, ":", ws, identifier, ws, "{", ws,
                   { linker_field, ws }, "}" ;

linker_field     = "left", ws, ":", ws, identifier, ws, ";"
                 | "right", ws, ":", ws, identifier, ws, ";"
                 | "output", ws, ":", ws, identifier, ws, ";"
                 | "on", ws, ":", ws, expression, ws, ";"
                 | "policy", ws, ":", ws, identifier, ws, ";"
                 | "where", ws, ":", ws, expression, ws, ";"
                 | "option", ws, identifier, ws, ":", ws, literal, ws, ";"
                 ;
```

### Explanation
Example:

```xtr
linkers {
  linker link_forms: link_on_normalized_mnemonic {
    left: row_to_form;
    right: operation_blocks;
    output: merged_form_candidate;
    policy: prefer_nearest;
  }
}
```

This tells XTRakt how to join fragments from separate parts of the source.

---

## 11. Record builders section

Record builders create final output records.

### EBNF
```ebnf
record_builders_section
                 = "record_builders", ws, "{", ws, { record_builder_decl, ws }, "}" ;

record_builder_decl
                 = "builder", ws, identifier, ws, ":", ws, identifier, ws, "{", ws,
                   { record_builder_field, ws }, "}" ;

record_builder_field
                 = "from", ws, ":", ws, identifier, ws, ";"
                 | "group_by", ws, ":", ws, expression, ws, ";"
                 | "into", ws, ":", ws, identifier, ws, ";"
                 | "option", ws, identifier, ws, ":", ws, literal, ws, ";"
                 ;
```

### Explanation
Example:

```xtr
record_builders {
  builder build_instructions: group_forms_by_mnemonic {
    from: merged_form_candidate;
    group_by: mnemonic;
    into: instruction;
  }
}
```

This assembles final records from normalized linked candidates.

---

## 12. Schema section

The schema section declares output types.

### EBNF
```ebnf
schema_section   = "schema", ws, "{", ws, { schema_decl, ws }, "}" ;

schema_decl      = entity_decl | schema_option ;

schema_option    = "option", ws, identifier, ws, ":", ws, literal, ws, ";" ;

entity_decl      = "entity", ws, identifier, ws, "{", ws, { entity_member, ws }, "}" ;

entity_member    = field_decl | constraint_decl ;

field_decl       = "field", ws, identifier, ws, ":", ws, type_ref, ws,
                   field_presence, ws, ";" ;

field_presence   = "required" | "optional" ;

constraint_decl  = "constraint", ws, identifier, ws, ":", ws, expression, ws, ";" ;
```

### Explanation
Example:

```xtr
schema {
  entity instruction {
    field id: identifier required;
    field mnemonic: mnemonic required;
    field title: string optional;
    field forms: array<instruction_form> required;
  }

  entity instruction_form {
    field id: identifier required;
    field opcode: opcode optional;
    field description: string optional;
  }
}
```

This declares the output schema in native form.

---

## 13. Type references

Types may be primitive, named, or generic.

### EBNF
```ebnf
type_ref         = primitive_type
                 | identifier
                 | array_type
                 | map_type
                 | union_type
                 ;

primitive_type   = "string"
                 | "integer"
                 | "number"
                 | "boolean"
                 | "null"
                 | "identifier"
                 | "mnemonic"
                 | "opcode"
                 | "pseudocode"
                 ;

array_type       = "array", ws, "<", ws, type_ref, ws, ">" ;

map_type         = "map", ws, "<", ws, type_ref, ws, ",", ws, type_ref, ws, ">" ;

union_type       = "union", ws, "<", ws, type_ref, ws, { ",", ws, type_ref, ws }, ">" ;
```

### Explanation
This allows:

```xtr
field aliases: array<string> optional;
field metadata: map<string, string> optional;
field value: union<string, integer> optional;
```

So XTRakt can represent both simple and rich structured fields.

---

## 14. Validators section

Validators configure record checking.

### EBNF
```ebnf
validators_section
                 = "validators", ws, "{", ws, { validator_decl, ws }, "}" ;

validator_decl   = "validator", ws, identifier, ws, [ ":", ws, identifier ], ws, "{", ws,
                   { validator_field, ws }, "}" ;

validator_field  = "mode", ws, ":", ws, identifier, ws, ";"
                 | "target", ws, ":", ws, identifier, ws, ";"
                 | "rule", ws, ":", ws, expression, ws, ";"
                 | "message", ws, ":", ws, string, ws, ";"
                 | "severity", ws, ":", ws, identifier, ws, ";"
                 ;
```

### Explanation
Example:

```xtr
validators {
  validator opcode_check {
    target: instruction_form;
    rule: has(opcode) or has(encoding_family);
    message: "instruction_form must have opcode or encoding_family";
    severity: error;
  }
}
```

This adds semantic validation beyond plain schema structure.

---

## 15. Emit section

The emit section describes outputs.

### EBNF
```ebnf
emit_section     = "emit", ws, "{", ws, { emit_decl, ws }, "}" ;

emit_decl        = "data", ws, emit_target
                 | "schema", ws, emit_target
                 ;

emit_target      = "{", ws, { emit_field, ws }, "}" ;

emit_field       = "format", ws, ":", ws, identifier, ws, ";"
                 | "path", ws, ":", ws, string, ws, ";"
                 | "option", ws, identifier, ws, ":", ws, literal, ws, ";"
                 ;
```

### Explanation
Example:

```xtr
emit {
  data {
    format: json;
    path: "out/data.json";
  }

  schema {
    format: xtrschema;
    path: "out/schema.xtr";
  }

  schema {
    format: json_schema;
    path: "out/schema.json";
  }
}
```

This allows multiple data and schema outputs.

---

## 16. Extensions section

Extensions integrate Lua or native modules.

### EBNF
```ebnf
extensions_section
                 = "extensions", ws, "{", ws, { extension_decl, ws }, "}" ;

extension_decl   = lua_decl | module_decl ;

lua_decl         = "lua", ws, identifier, ws, "{", ws, { lua_field, ws }, "}" ;

lua_field        = "path", ws, ":", ws, string, ws, ";"
                 | "hook", ws, ":", ws, identifier, ws, ";"
                 | "option", ws, identifier, ws, ":", ws, literal, ws, ";"
                 ;

module_decl      = "module", ws, identifier, ws, "{", ws, { module_field, ws }, "}" ;

module_field     = "path", ws, ":", ws, string, ws, ";"
                 | "kind", ws, ":", ws, identifier, ws, ";"
                 | "option", ws, identifier, ws, ":", ws, literal, ws, ";"
                 ;
```

### Explanation
Example:

```xtr
extensions {
  lua normalize_opcode {
    path: "lua/normalize_opcode.lua";
    hook: on_fragment;
  }

  module fast_tables {
    path: "modules/libxtr_table_decoder.so";
    kind: fragment_extractor;
  }
}
```

This lets a spec attach external functionality.

---

## 17. Expressions

Expressions are used in:
- `where`
- `constraint`
- `rule`
- `group_by`
- linker join conditions

### EBNF
```ebnf
expression       = logical_or ;

logical_or       = logical_and, { ws, "or", ws, logical_and } ;

logical_and      = equality, { ws, "and", ws, equality } ;

equality         = relational, { ws, ( "==" | "!=" ), ws, relational } ;

relational       = additive, { ws, ( "<" | "<=" | ">" | ">=" ), ws, additive } ;

additive         = multiplicative, { ws, ( "+" | "-" ), ws, multiplicative } ;

multiplicative   = unary, { ws, ( "*" | "/" ), ws, unary } ;

unary            = [ "not" | "-" ], ws, primary ;

primary          = literal
                 | identifier
                 | function_call
                 | field_access
                 | "(", ws, expression, ws, ")"
                 ;
```

### Explanation
This is a small expression language for filters and constraints.

Examples:

```xtr
where: type == "instruction";
rule: has(opcode) and mnemonic != "";
group_by: mnemonic;
```

---

## 18. Field access and function calls

These are used inside expressions.

### EBNF
```ebnf
field_access     = identifier, { ".", identifier } ;

function_call    = identifier, ws, "(", ws, [ argument_list ], ws, ")" ;

argument_list    = expression, { ws, ",", ws, expression } ;
```

### Explanation
Examples:

```xtr
payload.mnemonic
source.page
has(opcode)
length(forms)
normalize(mnemonic)
```

This makes the language expressive enough for filtering and constraints.

---

## 19. Literals

### EBNF
```ebnf
literal          = string
                 | number
                 | boolean
                 | null
                 | list_literal
                 | map_literal
                 ;

list_literal     = "[", ws, [ literal, { ws, ",", ws, literal } ], ws, "]" ;

map_literal      = "{", ws, [ map_entry, { ws, ",", ws, map_entry } ], ws, "}" ;

map_entry        = ( identifier | string ), ws, ":", ws, literal ;

boolean          = "true" | "false" ;

null             = "null" ;
```

### Explanation
These provide constant values in the language.

Examples:

```xtr
["Description", "Operation"]
{ mnemonic: "instruction", opcode: "opcode" }
true
42
null
```

---

## 20. Basic tokens

### EBNF
```ebnf
identifier       = ident_start, { ident_part } ;

ident_start      = letter | "_" ;

ident_part       = letter | digit | "_" | "-" ;

string           = quoted_string | triple_string ;

quoted_string    = '"', { string_char }, '"' ;

triple_string    = '"""', { triple_string_char }, '"""' ;

number           = integer, [ ".", digit, { digit } ] ;

integer          = digit, { digit } ;

letter           = "A" | "B" | "C" | "D" | "E" | "F" | "G"
                 | "H" | "I" | "J" | "K" | "L" | "M" | "N"
                 | "O" | "P" | "Q" | "R" | "S" | "T" | "U"
                 | "V" | "W" | "X" | "Y" | "Z"
                 | "a" | "b" | "c" | "d" | "e" | "f" | "g"
                 | "h" | "i" | "j" | "k" | "l" | "m" | "n"
                 | "o" | "p" | "q" | "r" | "s" | "t" | "u"
                 | "v" | "w" | "x" | "y" | "z" ;

digit            = "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" ;
```

### Explanation
These are the primitive lexical token rules.

---

## 21. Whitespace and comments

### EBNF
```ebnf
ws               = { whitespace | comment } ;

whitespace       = " " | "\t" | "\r" | "\n" ;

comment          = line_comment | block_comment ;

line_comment     = "//", { ? any character except newline ? }, [ "\n" ] ;

block_comment    = "/*", { ? any character sequence not closing comment ? }, "*/" ;
```

### Explanation
This makes the language flexible and readable.

---

## 22. Example full XTRakt file

Here is a complete example showing how the grammar fits together.

```xtr
xtrakt "0.1" {
  meta {
    name: "x86_64_manual";
    spec_version: "0.1";
    profile: "x86-64";
  }

  sources {
    source main {
      kind: text;
      path: "SOURCE.txt";
      encoding: "utf-8";
      format: pdf_text;
    }
  }

  preprocess {
    use normalize_whitespace;
    use collapse_soft_wraps;
    use preserve_tables;
  }

  extractors {
    extractor summary_table: match_table {
      title_pattern: "Instruction Summary Table";
      emit: table_fragment;
    }

    extractor summary_rows: match_table_row {
      from: summary_table;
      columns: {
        opcode: required;
        instruction: required;
        description: optional;
      }
      emit: table_row_fragment;
    }

    extractor semantics: match_labeled_block {
      labels: ["Description", "Operation", "Instruction Operand Encoding"];
      emit_by_label: {
        "Description": description_fragment,
        "Operation": operation_fragment,
        "Instruction Operand Encoding": operand_encoding_fragment
      };
    }
  }

  normalizers {
    normalizer row_to_form: promote_table_row_to_form_candidate {
      from: summary_rows;
      into: instruction_form_candidate;
      field_map: {
        mnemonic: "instruction",
        opcode: "opcode",
        description: "description"
      };
    }
  }

  linkers {
    linker link_semantics: link_on_normalized_mnemonic {
      left: row_to_form;
      right: semantics;
      output: merged_form_candidate;
      policy: prefer_nearest;
    }
  }

  record_builders {
    builder build_instructions: group_forms_by_mnemonic {
      from: merged_form_candidate;
      group_by: mnemonic;
      into: instruction;
    }
  }

  schema {
    entity instruction {
      field id: identifier required;
      field mnemonic: mnemonic required;
      field title: string optional;
      field forms: array<instruction_form> required;
    }

    entity instruction_form {
      field id: identifier required;
      field mnemonic: mnemonic required;
      field opcode: opcode optional;
      field description: string optional;
      field operation: pseudocode optional;
    }
  }

  validators {
    validator form_integrity {
      target: instruction_form;
      rule: has(opcode) or has(description);
      message: "instruction_form should have opcode or description";
      severity: warning;
    }
  }

  emit {
    data {
      format: json;
      path: "out/data.json";
    }

    schema {
      format: json_schema;
      path: "out/schema.json";
    }

    schema {
      format: xtrschema;
      path: "out/schema.xtr";
    }
  }

  extensions {
    lua normalize_opcode {
      path: "lua/normalize_opcode.lua";
      hook: on_fragment;
    }
  }
}
```

---

## 23. Notes on semantics versus grammar

This EBNF defines **syntax only**, not full meaning.

For example, the grammar can parse:

```xtr
left: row_to_form;
right: semantics;
```

But the grammar alone does **not** enforce:
- that `row_to_form` exists
- that `semantics` produces compatible outputs
- that `instruction_form` is declared before use
- that `json_schema` is a valid emitter in the implementation

Those are **semantic validation rules**, not grammar rules.

---

## 24. Recommended semantic checks

A compliant XTRakt implementation should also validate:

1. all referenced identifiers exist
2. all type references resolve
3. all extractor kinds are known or provided by extensions
4. all emitted fragment types are valid
5. all schema entities are unique
6. all field names within an entity are unique
7. `group_by` expressions are meaningful for the source type
8. extension hooks refer to valid hook points
9. emit formats are supported
10. validator targets refer to defined record or entity types

---

## 25. Future grammar extensions

Likely future additions include:

- explicit `import` statements
- namespaces/modules
- reusable macros
- pattern combinators
- richer regex and structural match syntax
- typed expressions
- destructuring captures
- first-class provenance annotations
- rule inheritance
- profile inclusion

---

## 26. Final note

This EBNF is a good **v0.1 parsing grammar** for XTRakt because it already supports:

- declarative source definition
- extraction pipelines
- table-oriented parsing
- candidate normalization
- linking and assembly
- schema declaration
- validation
- emission
- Lua/native extension attachment

