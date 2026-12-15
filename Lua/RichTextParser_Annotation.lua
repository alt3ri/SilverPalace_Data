local RichTextParser_Annotation = _SP.MakeClass("Util/RichTextUtil/RichTextParserBase")

function RichTextParser_Annotation:GetParserType()
  return self.RichTextUtilConfig.ParserType.Annotation
end

function RichTextParser_Annotation:GetRegEx()
  return "<C_AnnotationTable_Name.->"
end

function RichTextParser_Annotation:ParseMatchedLine(MatchedLine)
  local AnnotationTableID = string.match(MatchedLine, "ID=\"(.-)\"")
  if not AnnotationTableID then
    _SP.Logger.LogWarn("RichTextParser_Annotation:ParseMatchedLine - %s Cannot find ID", MatchedLine)
    return ""
  end
  local AnnotationTableIDNumber = tonumber(AnnotationTableID)
  if not AnnotationTableIDNumber then
    _SP.Logger.LogWarn("RichTextParser_Annotation:ParseMatchedLine - %s ID is not number", MatchedLine)
    return ""
  end
  local TableConfigInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Annotation, AnnotationTableIDNumber)
  _SP.Logger.LogWarn("RichTextParser_Annotation:ParseMatchedLine - can't find ID %s in C_Annotation Table", AnnotationTableIDNumber)
  if not TableConfigInfo then
    return ""
  end
  local NameMultiLanguageID = TableConfigInfo.Name
  local NameText = _SP.MultiLanguageManager:GetLanguageTransData(NameMultiLanguageID)
  return NameText
end

return RichTextParser_Annotation
