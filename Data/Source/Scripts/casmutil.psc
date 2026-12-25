scriptName CASMUtil hidden
{CASM helper functions.
 1.8 fix: save file names are built from plain ASCII only.
 The old ToUpperCase() cut the first character of the player name in half
 and passed Chinese / Japanese / Korean / accented bytes straight into
 Game.SaveGame() as the file name, which crashed the game for those players.}

; Returns a save-file-safe version of the character name.
; Keeps only A-Z, a-z, 0-9, space, "-" and "_" (single bytes, never part of a
; multi-byte character). If nothing usable is left (for example a fully
; Chinese name), returns "Player".
String function SafeSaveName(String NameArg) global

	String Result = ""
	Int Len = StringUtil.GetLength(NameArg)
	Int i = 0
	Int Kept = 0
	Bool HasLetter = false
	while i < Len && Kept < 24
		; AsOrd returns the raw byte. Bytes of multi-byte characters come back
		; negative or above 127, so they never match the ranges below.
		Int Code = StringUtil.AsOrd(StringUtil.GetNthChar(NameArg, i))
		if (Code >= 48 && Code <= 57) || (Code >= 65 && Code <= 90) || (Code >= 97 && Code <= 122)
			Result += StringUtil.AsChar(Code)
			Kept += 1
			HasLetter = true
		elseIf (Code == 32 || Code == 45 || Code == 95) && Kept > 0
			Result += StringUtil.AsChar(Code)
			Kept += 1
		endIf
		i += 1
	endWhile

	if !HasLetter
		return "Player"
	endIf

	; strip trailing spaces / dashes / underscores
	Int EndPos = StringUtil.GetLength(Result)
	Bool Trimming = true
	while EndPos > 0 && Trimming
		Int LastCode = StringUtil.AsOrd(StringUtil.GetNthChar(Result, EndPos - 1))
		if LastCode == 32 || LastCode == 45 || LastCode == 95
			EndPos -= 1
		else
			Trimming = false
		endIf
	endWhile
	if EndPos < StringUtil.GetLength(Result)
		Result = StringUtil.Substring(Result, 0, EndPos)
	endIf
	return Result
endFunction

; Kept so nothing that still calls the old name breaks. Now ASCII-safe.
String function ToUpperCase(String stringArg) global

	return SafeSaveName(stringArg) + " "
endFunction
