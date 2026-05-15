/*
 * XTRakt.g
 * DParser grammar for the XTRakt specification language.
 *
 * Design notes:
 * - Uses ::= for productions.
 * - Uses () * + ? for grouping and repetition.
 * - Uses single-quoted terminals and /i for case-insensitive keywords.
 * - Uses regex terminals for identifiers, numbers, and quoted strings.
 *
 * References:
 * - Rule syntax with ::= and alternation: libdparser-docs.txt, lines 900, 906
 * - Grouping/repetition operators: libdparser-docs.txt, lines 105-106, 111
 * - Single-quoted terminals: libdparser-docs.txt, line 137
 * - Case-insensitive terminals /i: libdparser-docs.txt, line 182
 * - Regex terminals / examples: libdparser-docs.txt, lines 166, 818-825
 */

/* ----------------------------- */
/* Whitespace / comments helpers */
/* ----------------------------- */

ws ::= (space | line_comment | block_comment)*;
space ::= "[ \t\r\n]+";
line_comment ::= "//[^\n]*";
block_comment ::= "/\\*([^*]|\\*+[^*/])*\\*+/";

/* ------------- */
/* Lexical rules */
/* ------------- */

identifier ::= "[A-Za-z_][A-Za-z0-9_-]*";
integer ::= "[0-9]+";
number ::= "-?[0-9]+(\\.[0-9]+)?([eE][+-]?[0-9]+)?";
dq_string ::= "\"([^\"\\\\]|\\\\.)*\"";
sq_string ::= "'([^'\\\\]|\\\\.)*'";
triple_string ::= "\"\"\"([\\s\\S]*?)\"\"\"";

string ::= triple_string | dq_string | sq_string;

true_literal ::= 'true'/i;
false_literal ::= 'false'/i;
null_literal ::= 'null'/i;

/* ---------- */
/* Punctuation */
/* ---------- */

lcurly ::= '{';
rcurly ::= '}';
lparen ::= '(';
rparen ::= ')';
lbrack ::= '[';
rbrack ::= ']';
langle ::= '<';
rangle ::= '>';
comma ::= ',';
colon ::= ':';
semicolon ::= ';';
dot ::= '.';

/* -------- */
/* Keywords */
/* -------- */

kw_xtrakt ::= 'xtrakt'/i;
kw_meta ::= 'meta'/i;
kw_sources ::= 'sources'/i;
kw_source ::= 'source'/i;
kw_kind ::= 'kind'/i;
kw_path ::= 'path'/i;
kw_encoding ::= 'encoding'/i;
kw_format ::= 'format'/i;
kw_option ::= 'option'/i;

kw_preprocess ::= 'preprocess'/i;
kw_use ::= 'use'/i;

kw_extractors ::= 'extractors'/i;
kw_from ::= 'from'/i;
kw_pattern ::= 'pattern'/i;
kw_title_pattern ::= 'title_pattern'/i;
kw_labels ::= 'labels'/i;
kw_emit ::= 'emit'/i;
kw_emit_by_label ::= 'emit_by_label'/i;
kw_columns ::= 'columns'/i;
kw_where ::= 'where'/i;
kw_required ::= 'required'/i;
kw_optional ::= 'optional'/i;

kw_normalizers ::= 'normalizers'/i;
kw_into ::= 'into'/i;
kw_field_map ::= 'field_map'/i;

kw_linkers ::= 'linkers'/i;
kw_left ::= 'left'/i;
kw_right ::= 'right'/i;
kw_output ::= 'output'/i;
kw_on ::= 'on'/i;
kw_policy ::= 'policy'/i;
kw_prefer_nearest ::= 'prefer_nearest'/i;

kw_record_builders ::= 'record_builders'/i;
kw_group_by ::= 'group_by'/i;

kw_schema ::= 'schema'/i;
kw_entity ::= 'entity'/i;
kw_field ::= 'field'/i;
kw_constraint ::= 'constraint'/i;
kw_array ::= 'array'/i;
kw_map ::= 'map'/i;
kw_union ::= 'union'/i;
kw_string ::= 'string'/i;
kw_integer ::= 'integer'/i;
kw_number ::= 'number'/i;
kw_boolean ::= 'boolean'/i;
kw_null ::= 'null'/i;

kw_validators ::= 'validators'/i;
kw_validator ::= 'validator'/i;
kw_mode ::= 'mode'/i;
kw_target ::= 'target'/i;
kw_rule ::= 'rule'/i;
kw_message ::= 'message'/i;
kw_severity ::= 'severity'/i;
kw_error ::= 'error'/i;
kw_warning ::= 'warning'/i;

kw_extensions ::= 'extensions'/i;
kw_lua ::= 'lua'/i;
kw_hook ::= 'hook'/i;
kw_on_fragment ::= 'on_fragment'/i;
kw_module ::= 'module'/i;

kw_data ::= 'data'/i;
kw_json ::= 'json'/i;
kw_json_schema ::= 'json_schema'/i;
kw_xtrschema ::= 'xtrschema'/i;
kw_xsd ::= 'xsd'/i;

/* ---------------- */
/* Top-level grammar */
/* ---------------- */

document ::= ws kw_xtrakt ws string ws lcurly ws top_level_section* ws rcurly ws;

top_level_section ::=
    meta_section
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

/* ---- */
/* Meta */
/* ---- */

meta_section ::= kw_meta ws lcurly ws meta_entry* ws rcurly ws;

meta_entry ::= identifier ws colon ws literal ws semicolon ws;

/* ------- */
/* Sources */
/* ------- */

sources_section ::= kw_sources ws lcurly ws source_decl* ws rcurly ws;

source_decl ::= kw_source ws identifier ws lcurly ws source_field* ws rcurly ws;

source_field ::=
    kw_kind ws colon ws identifier ws semicolon ws
  | kw_path ws colon ws string ws semicolon ws
  | kw_encoding ws colon ws string ws semicolon ws
  | kw_format ws colon ws identifier ws semicolon ws
  | kw_option ws identifier ws colon ws literal ws semicolon ws
  ;

/* ---------- */
/* Preprocess */
/* ---------- */

preprocess_section ::= kw_preprocess ws lcurly ws preprocess_decl* ws rcurly ws;

preprocess_decl ::= kw_use ws qualified_name ws call_args? ws semicolon ws;

/* ---------- */
/* Extractors */
/* ---------- */

extractors_section ::= kw_extractors ws lcurly ws extractor_decl* ws rcurly ws;

extractor_decl ::= identifier ws colon ws identifier ws lcurly ws extractor_field* ws rcurly ws;

extractor_field ::=
    kw_from ws colon ws identifier ws semicolon ws
  | kw_pattern ws colon ws string ws semicolon ws
  | kw_title_pattern ws colon ws string ws semicolon ws
  | kw_labels ws colon ws list_literal ws semicolon ws
  | kw_emit ws colon ws identifier ws semicolon ws
  | kw_emit_by_label ws colon ws map_literal ws semicolon ws
  | kw_columns ws colon ws columns_block ws
  | kw_where ws colon ws expression ws semicolon ws
  | kw_option ws identifier ws colon ws literal ws semicolon ws
  ;

columns_block ::= lcurly ws column_decl* ws rcurly ws;

column_decl ::= identifier ws colon ws column_mode ws call_args? ws semicolon ws;

column_mode ::= kw_required | kw_optional;

/* ----------- */
/* Normalizers */
/* ----------- */

normalizers_section ::= kw_normalizers ws lcurly ws normalizer_decl* ws rcurly ws;

normalizer_decl ::= identifier ws colon ws identifier ws lcurly ws normalizer_field* ws rcurly ws;

normalizer_field ::=
    kw_from ws colon ws identifier ws semicolon ws
  | kw_into ws colon ws identifier ws semicolon ws
  | kw_field_map ws colon ws map_literal ws semicolon ws
  | kw_where ws colon ws expression ws semicolon ws
  | kw_option ws identifier ws colon ws literal ws semicolon ws
  ;

/* ------- */
/* Linkers */
/* ------- */

linkers_section ::= kw_linkers ws lcurly ws linker_decl* ws rcurly ws;

linker_decl ::= identifier ws colon ws identifier ws lcurly ws linker_field* ws rcurly ws;

linker_field ::=
    kw_left ws colon ws identifier ws semicolon ws
  | kw_right ws colon ws identifier ws semicolon ws
  | kw_output ws colon ws identifier ws semicolon ws
  | kw_on ws colon ws expression ws semicolon ws
  | kw_policy ws colon ws identifier ws semicolon ws
  | kw_where ws colon ws expression ws semicolon ws
  | kw_option ws identifier ws colon ws literal ws semicolon ws
  ;

/* ---------------- */
/* Record builders  */
/* ---------------- */

record_builders_section ::= kw_record_builders ws lcurly ws record_builder_decl* ws rcurly ws;

record_builder_decl ::= identifier ws colon ws identifier ws lcurly ws record_builder_field* ws rcurly ws;

record_builder_field ::=
    kw_from ws colon ws identifier ws semicolon ws
  | kw_group_by ws colon ws expression ws semicolon ws
  | kw_into ws colon ws identifier ws semicolon ws
  | kw_option ws identifier ws colon ws literal ws semicolon ws
  ;

/* ------ */
/* Schema */
/* ------ */

schema_section ::= kw_schema ws lcurly ws schema_decl* ws rcurly ws;

schema_decl ::= entity_decl | schema_option;

schema_option ::= kw_option ws identifier ws colon ws literal ws semicolon ws;

entity_decl ::= kw_entity ws identifier ws lcurly ws entity_member* ws rcurly ws;

entity_member ::= field_decl | constraint_decl;

field_decl ::= kw_field ws identifier ws colon ws type_ref ws field_presence ws semicolon ws;

field_presence ::= kw_required | kw_optional;

constraint_decl ::= kw_constraint ws identifier ws colon ws expression ws semicolon ws;

type_ref ::= primitive_type | identifier | array_type | map_type | union_type;

primitive_type ::=
    kw_string
  | kw_integer
  | kw_number
  | kw_boolean
  | kw_null
  ;

array_type ::= kw_array ws langle ws type_ref ws rangle;
map_type ::= kw_map ws langle ws type_ref ws comma ws type_ref ws rangle;
union_type ::= kw_union ws langle ws type_ref ws (comma ws type_ref ws)+ rangle;

/* ---------- */
/* Validators */
/* ---------- */

validators_section ::= kw_validators ws lcurly ws validator_decl* ws rcurly ws;

validator_decl ::= kw_validator ws identifier ws (colon ws identifier ws)? lcurly ws validator_field* ws rcurly ws;

validator_field ::=
    kw_mode ws colon ws identifier ws semicolon ws
  | kw_target ws colon ws identifier ws semicolon ws
  | kw_rule ws colon ws expression ws semicolon ws
  | kw_message ws colon ws string ws semicolon ws
  | kw_severity ws colon ws severity_value ws semicolon ws
  | kw_option ws identifier ws colon ws literal ws semicolon ws
  ;

severity_value ::= kw_error | kw_warning | identifier;

/* ---- */
/* Emit */
/* ---- */

emit_section ::= kw_emit ws lcurly ws emit_field* ws rcurly ws;

emit_field ::=
    kw_data ws colon ws identifier ws semicolon ws
  | kw_format ws colon ws output_format ws semicolon ws
  | kw_path ws colon ws string ws semicolon ws
  | kw_option ws identifier ws colon ws literal ws semicolon ws
  ;

output_format ::= kw_json | kw_json_schema | kw_xtrschema | kw_xsd | identifier;

/* ---------- */
/* Extensions */
/* ---------- */

extensions_section ::= kw_extensions ws lcurly ws extension_decl* ws rcurly ws;

extension_decl ::= identifier ws colon ws extension_kind ws lcurly ws extension_field* ws rcurly ws;

extension_kind ::= kw_lua | identifier;

extension_field ::=
    kw_hook ws colon ws identifier ws semicolon ws
  | kw_on_fragment ws colon ws identifier ws semicolon ws
  | kw_module ws colon ws string ws semicolon ws
  | kw_kind ws colon ws identifier ws semicolon ws
  | kw_option ws identifier ws colon ws literal ws semicolon ws
  ;

/* ---------------- */
/* Shared structures */
/* ---------------- */

call_args ::= lparen ws argument_list? ws rparen;

argument_list ::= expression ws (comma ws expression ws)* comma?;

/* Literals */

literal ::=
    string
  | number
  | integer
  | true_literal
  | false_literal
  | null_literal
  | list_literal
  | map_literal
  ;

/* JSON-ish list/map literals with optional trailing comma */

list_literal ::= lbrack ws (expression ws (comma ws expression ws)* comma?)? rbrack;

map_literal ::= lcurly ws (map_entry ws (comma ws map_entry ws)* comma?)? rcurly;

map_entry ::= map_key ws colon ws expression;
map_key ::= identifier | string;

/* --------------- */
/* Qualified names */
/* --------------- */

qualified_name ::= identifier ws (dot ws identifier ws)*;

/* ---------------------- */
/* Expression subgrammar  */
/* ---------------------- */

/*
 * Conservative expression grammar suitable for config predicates,
 * selectors, function calls, member access, arrays, maps, and simple ops.
 */

expression ::= logical_or_expr;

logical_or_expr ::= logical_and_expr (ws '||' ws logical_and_expr)*;
logical_and_expr ::= equality_expr (ws '&&' ws equality_expr)*;
equality_expr ::= relational_expr (ws equality_op ws relational_expr)*;
relational_expr ::= additive_expr (ws relational_op ws additive_expr)*;
additive_expr ::= multiplicative_expr (ws additive_op ws multiplicative_expr)*;
multiplicative_expr ::= unary_expr (ws multiplicative_op ws unary_expr)*;

unary_expr ::=
    unary_op ws unary_expr
  | postfix_expr
  ;

postfix_expr ::= primary_expr (ws postfix_suffix)*;

postfix_suffix ::=
    member_suffix
  | index_suffix
  | call_suffix
  ;

member_suffix ::= dot ws identifier;
index_suffix ::= lbrack ws expression ws rbrack;
call_suffix ::= lparen ws argument_list? ws rparen;

primary_expr ::=
    literal
  | qualified_name
  | lparen ws expression ws rparen
  ;

equality_op ::= '==' | '!=';
relational_op ::= '<=' | '>=' | '<' | '>';
additive_op ::= '+' | '-';
multiplicative_op ::= '*' | '/' | '%';
unary_op ::= '!' | '-' | '+';
