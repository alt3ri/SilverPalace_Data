local RichTextUtilConfig = {}
local ParserType = {
  None = 0,
  InputActionImage = 1,
  InputTypeOnly = 2,
  Time = 3,
  Address = 4,
  Blank = 5,
  Date = 6,
  Number = 7,
  Gender = 8,
  Annotation = 9,
  Localize = 10,
  NBSP = 11,
  WP_Blackboard = 12,
  PlayerName = 13,
  TextMask = 14,
  GenderNoBracket = 15
}
RichTextUtilConfig.ParserType = ParserType
RichTextUtilConfig.RichTextParserPriority = {
  ParserType.InputTypeOnly,
  ParserType.InputActionImage,
  ParserType.Time,
  ParserType.Address,
  ParserType.Blank,
  ParserType.Date,
  ParserType.Number,
  ParserType.Gender,
  ParserType.GenderNoBracket,
  ParserType.Annotation,
  ParserType.Localize,
  ParserType.NBSP,
  ParserType.WP_Blackboard,
  ParserType.PlayerName,
  ParserType.TextMask
}
RichTextUtilConfig.ReParserNameList = {
  RichTextUtilConfig.ParserType.InputActionImage,
  RichTextUtilConfig.ParserType.InputTypeOnly,
  RichTextUtilConfig.ParserType.Localize
}
return RichTextUtilConfig
