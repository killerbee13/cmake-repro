/* *****************************************************************************
 * Vellum
 * Copyright (c) 2023 Bee (@killerbee13), Daniel (@mr-martian), Dusty
 * (@d-us-vb), Richard (@CodeTriangle)
 * ****************************************************************************/
// clang-format off
%option unicode dotall nodefault

%option token-type="Token"
%option exception="std::invalid_argument(\"Scanner jammed\")"

//%option ctorarg=""
//%option ctorinit="_filename(std::move(filename))"
%option freespace

%top{
#include "token.hpp"

// clang-format off
%}

%class{
%}

%init{
%}

WHITESPACE	[[:space:]]+
ILCOMMENT	"//"([^\n]|\\\n)*\n
MLCOMMENT	"/*"(.|\n)*?"*/"
NAME			[[:alpha:]_][[:alnum:]_]*
UFLT			[0-9]*([0-9]|\.[0-9]|[0-9]\.)[0-9]*([Ee][-+]?[0-9]+)?
UOCT			0[Oo][0-7]+
UHEX			0[Xx][[:xdigit:]]+
UBIN			0[Bb][01]+
UDEC			0|[1-9][0-9]*
UINT			({UOCT}|{UHEX}|{UDEC})([Uu]?|[Uu][Ll]{0,2})
CHAR			'(\\.|[^\\\n'])*'
STRING		\"(\\.|\\\r?\n|[^\\\n"])*\"

literal_int [+-]?(0[ob])?[0-9]+|0x[[:xdigit:]]+
digit	[0-9]
hex_quad	[[:xdigit:]]{4}
decimal_int {digit}+
hexfloat		{digit}
literal_float	[+-]?({digit}+(\.{digit}*)?|\.{digit}+)([eE][-+]?{digit}+)?|{hexfloat}
named_UCN	"\\N{"[^"}\n"]+"}"
UCN	(?x)"\\u"{hex_quad} \
	| "\\U"{hex_quad}{hex_quad} \
	| "\\u{"[[:xdigit:]]+"}" \
	| {named_UCN}
simple_escape	\\[?0abfnrtv\"']
escape_sequence	{simple_escape}|"\\x"([[:xdigit:]][[:xdigit:]]?|"{"[[:xdigit:]]+"}")
literal_string (?m)\"([^"\"\\\n"]|{escape_sequence}|{UCN}|(?:\\\n))*\"
illegal_escape	\\[^?0abfnrtv\"']
illegal_string (?m)\"([^"\"\\"]|{escape_sequence}|{UCN}|(?:\\\n)|{illegal_escape})*\"

identifier	\p{Letter}[\p{Letter}\d_]*

%x COMMENT

%%

"/*"	{ start(COMMENT);  }
<COMMENT>{
"*/"	{ start(INITIAL); }
[^*]+	{ } // ignore everything in comments
"*"+[^*/]*	{ } // ignore *s not followed by /
<<EOF>>	{ lexer_error("Block comment not ended before end of file"); co_return; }
}
"//"[^\n]* {  }

{identifier}	{ return token(Token::a); }
.					{ return token(Token::b); }

<<EOF>>			{ return token(Token::c); }

%%
