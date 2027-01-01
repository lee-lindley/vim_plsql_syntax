# Folding

Folding details for the [vim_plsql_syntax](README.md) *plsql.vim* syntax file.

- [Procedures and Functions](#procedures-and-functions-folding)
- [Parentheses Folding](#parentheses-folding)
- [*SELECT*/*FROM* Folding](#selectfrom-folding)
- [*UPDATE/MERGE SET* Folding](#updatemerge-set-folding)

To turn on syntax folding, set `g:plsql_fold` as in [Options](README.md#options) and reload the syntax file:

```vim
:let plsql_fold = 1
:set syntax=plsql
```

If you habitually do not put the procedure/function name in the *END* statement of the definition, you might want to disable folding for procedures with `g:plsql_disable_procedure_fold`. See [Options](README.md#options).

```vim
:let plsql_disable_procedure_fold = 1
:set syntax=plsql
```

The reason is that it will search to the end of the file on each procedure/function declaration looking for it.  On a large file without the procedure name in closing END statement searching to the end for each match can be expensive.

In the [Installation](README.md#installation) section there are some suggestions for your *.vimrc* file, including how to turn on folding automatically without having to open all folds every time you open a file.

Folding is defined for

* PROCEDURE/FUNCTION
* multi-line comments
* multi-line string literals including those created with the Q-quote operator
* BEGIN ... END; blocks including those that encompass the body of a procedure if the procedure is not matched
* CASE ... END conditional blocks, both SQL and PL/SQL (END CASE;)
* IF ... END IF; conditional blocks
* LOOP ... END LOOP; repeat blocks
* CURSOR ... ;
* ( ... ) parentheses groups
* *SELECT* ... *FROM* 
* *UPDATE/MERGE SET* assignments

## Procedures and Functions Folding

Folding for Procedures and Functions is limited. It only works if the *END* statement includes the procedure/function name before the semicolon. Although Oracle makes it optional, we cannot. If you do not have the procedure/function name in the *END* statement, you can still fold the *BEGIN/END* block that comprises the procedure body, but the specification part will not fold.

One tricky thing about folding Procedures and Functions, is that if your cursor is on the top line and on that line there is an opening paren for a multi-line paren group (method parameters), and you do **zc**, the paren group will fold first.  You must move your cursor below the closing paren to fold the Procedure/Function or else use **zC** to fold both.

Independent *BEGIN/END* blocks inside the procedure body cannot fold.  If *plsqlBlock* was contained in *plsqlProcedure*, it would start at the *BEGIN* keyword of the Procedure and consume it along with the *END* keyword. There does not appear to be any way to make them coexist using methods I tried.

Local Procedures and Functions in the specification (between *IS* (or *AS*) and *BEGIN*) can fold if they meet the other criteria (named *END* statement). Unlike the outer Procedure/Function, an unmatched local method cannot fold on the *BEGIN/END* pair.

## Parentheses Folding

One nice thing about parentheses folding is that it can work on SQL *WITH* clauses

```plsql
WITH a AS (
    SELECT
        x, y, z
    FROM mytable
)
, b AS (
    SELECT
        x, y, z
    FROM mytable
)
SELECT * from a,b
;
```

The line beginning "WITH a AS (" through the line containing ")" will fold. The line containing ",b AS (" through the line containing ")" will fold.

> if you put both the closing paren of the first *WITH* clause (aka Common Table Expression or *CTE*),
> and the opening paren of the next *CTE* on the same line, then it lumps it all into a single fold block. Too bad.

This also works with the old style Oracle inline views with the same caveat about closing and opening parens needing to be on separate lines.

For this screenshot *foldcolumn* is set to 2. You can see on the left where folds can be done and what is included in the fold.

| Screenshot 1 - SQL View folding |
|:--:|
| ![screenshot_with_folding.gif](images/screenshot_with_folding.gif) |

## *SELECT*/*FROM* Folding

If *FROM* is on a line that starts only with white space, then it will not be included in the fold. If *FROM* is on the same line with something inside the select list, it will be scooped up into the fold (which is probably not what you want).  In the preferred case only the line with *SELECT* and all lines up until the line with *FROM* will fold.  *SELECT*/*FROM* pairs in column list scalar subqueries will be consumed recursively and can fold as well (though it seems unlikely you would want to considering you are returning a single value in the select list).

As with the example in [Parentheses Folding](#parentheses-folding), if the *SELECT* keyword shares a line with a prior foldable end match, such as a closing paren, then it will collapse with it into a single fold. That makes this example ugly:

```plsql
WITH a AS (
    SELECT ...
    FROM abc
    WHERE ...
) SELECT     abc
            ,def
            ,ghi
FROM a;
```
If you fold the Parentheses group starting on any line, it will fold everything up until the bottom *FROM* as it consumes the second logical fold group (SELECT/FROM) along with the Parentheses group.

## *UPDATE/MERGE SET* Folding

The comma separated list of assignments after the *SET* keyword, whether in an *UPDATE* statement or in the *WHEN NOT MATCHED THEN UPDATE* section of a *MERGE*, can be a long list. We can
fold the assignments.

Other components of a *MERGE* are inside parentheses which can be folded.

If the term that ends the *SET* assignments is on a separate line, then it is not included in the fold.  This is similar to the discussion about *FROM* in [*SELECT*/*FROM* Folding](#selectfrom-folding).
