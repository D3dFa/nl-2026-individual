fun escape s =
    String.translate
      (fn #"&" => "&amp;"
        | #"<" => "&lt;"
        | #">" => "&gt;"
        | #"\"" => "&quot;"
        | #"'" => "&apos;"
        | c => String.str c)
      s

fun stripEnd s =
    let val n = String.size s
    in if n > 0 andalso
          (String.sub(s, n - 1) = #"\n" orelse String.sub(s, n - 1) = #"\r")
       then stripEnd (String.substring(s, 0, n - 1)) else s
    end

fun item line =
    case String.fields (fn c => c = #"|") line of
        [id, name, amount] =>
          if id <> "" andalso name <> "" andalso amount <> "" andalso
             List.all Char.isDigit (String.explode amount)
          then "  <item id=\"" ^ escape id ^ "\"><name>" ^ escape name ^
               "</name><quantity>" ^ amount ^ "</quantity></item>\n"
          else raise Fail ("Invalid record: " ^ line)
      | _ => raise Fail ("Expected 3 fields: " ^ line)

fun convert () =
    let val input = TextIO.openIn "input.txt"
        val output = TextIO.openOut "output.xml"
        fun loop () =
            case TextIO.inputLine input of
                NONE => ()
              | SOME row =>
                  (if stripEnd row = "" then () else
                       TextIO.output(output, item (stripEnd row));
                   loop ())
    in
        TextIO.output(output, "<inventory>\n");
        loop ();
        TextIO.output(output, "</inventory>\n");
        TextIO.closeIn input;
        TextIO.closeOut output
    end

val _ = (convert (); OS.Process.exit OS.Process.success)
        handle e =>
          (TextIO.output(TextIO.stdErr, General.exnMessage e ^ "\n");
           OS.Process.exit OS.Process.failure)
