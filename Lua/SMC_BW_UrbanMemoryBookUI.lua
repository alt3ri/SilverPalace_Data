local SMC_BW_UrbanMemoryBookUI = {}
SMC_BW_UrbanMemoryBookUI.WidgetPanelList = {
  {
    WidgetName = "UMG_UrbanMemoryUI_View_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_UrbanMemoryBookUI/UMG_UrbanMemoryUI_View_Main.UMG_UrbanMemoryUI_View_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_UrbanMemoryBookUI/Controller/c_UMG_UrbanMemoryUI_View_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BookCollectionContentUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_BW_UrbanMemoryBookUI.BookTextPosToWidget = {
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Painting] = {
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author1] = {
      "Infomation_Text_SPTextBlock_Title_Text",
      "Infomation_Text_SPTextBlock_Title_Visibility"
    },
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content1] = {
      "Infomation_Text_SPRichTextBlock_Description_Text",
      "Infomation_Text_SPRichTextBlock_Description_Visibility"
    },
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author2] = {
      "Infomation_Text_Text_Signature_Text",
      "Infomation_Text_Text_Signature_Visibility"
    }
  },
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Letter] = {
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author1] = {
      "Letter_Text_SPTextBlock_Name_Text",
      "Letter_Text_SPTextBlock_Name_Visibility"
    },
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content1] = {
      "Letter_Text_SPRichTextBlock_Content_Text",
      "Letter_Text_SPRichTextBlock_Content_Visibility"
    },
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author2] = {
      "Letter_Text_SPTextBlock_Author_Text",
      "Letter_Text_SPTextBlock_Author_Visibility"
    }
  },
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Stone] = {
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content1] = {
      "StoneTablet_Text_SPRichTextBlock_Content_Text",
      "StoneTablet_Text_SPRichTextBlock_Content_Visibility"
    }
  },
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Book] = {
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Title] = {
      "Book_Text_SPTextBlock_Title_Text",
      "Book_Text_SPTextBlock_Title_Visibility"
    },
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author1] = {
      "Book_Text_SPTextBlock_Author_Text",
      "Book_Text_SPTextBlock_Author_Visibility"
    },
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content1] = {
      "Book_Text_SPRichTextBlock_Content_Text",
      "Book_Text_SPRichTextBlock_Content_Visibility"
    }
  },
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Paper] = {
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Title] = {
      "Book_Text_SPTextBlock_Title_Text",
      "Book_Text_SPTextBlock_Title_Visibility"
    },
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Author1] = {
      "Book_Text_SPTextBlock_Author_Text",
      "Book_Text_SPTextBlock_Author_Visibility"
    },
    [_SP.DataManager.DataEnumTypeConfig.BookTextPosition.Content1] = {
      "Book_Text_SPRichTextBlock_Content_Text",
      "Book_Text_SPRichTextBlock_Content_Visibility"
    }
  }
}
SMC_BW_UrbanMemoryBookUI.BookWidgetType = {
  Painting = 1,
  Letter = 2,
  Stone = 3,
  Book = 4
}
SMC_BW_UrbanMemoryBookUI.BookUITypeToWidgetTypeMap = {
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Painting] = SMC_BW_UrbanMemoryBookUI.BookWidgetType.Painting,
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Letter] = SMC_BW_UrbanMemoryBookUI.BookWidgetType.Letter,
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Stone] = SMC_BW_UrbanMemoryBookUI.BookWidgetType.Stone,
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Paper] = SMC_BW_UrbanMemoryBookUI.BookWidgetType.Book,
  [_SP.DataManager.DataEnumTypeConfig.BookUIType.Book] = SMC_BW_UrbanMemoryBookUI.BookWidgetType.Book
}
SMC_BW_UrbanMemoryBookUI.BookWidgetTypeParam = {
  [SMC_BW_UrbanMemoryBookUI.BookWidgetType.Painting] = {
    WidgetNameInView = "Infomation_Text",
    ScrollName = "SPScrollBox"
  },
  [SMC_BW_UrbanMemoryBookUI.BookWidgetType.Letter] = {
    WidgetNameInView = "Letter_Text",
    ScrollName = "SPScrollBox"
  },
  [SMC_BW_UrbanMemoryBookUI.BookWidgetType.Stone] = {
    WidgetNameInView = "StoneTablet_Text",
    ScrollName = "SPScrollBox"
  },
  [SMC_BW_UrbanMemoryBookUI.BookWidgetType.Book] = {
    WidgetNameInView = "Book_Text",
    ScrollName = "SPScrollBox_61"
  }
}
SMC_BW_UrbanMemoryBookUI.ImageLoadType = {IconImage = 1, QualityImage = 2}
SMC_BW_UrbanMemoryBookUI.QualityPath = {
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.White] = "/Script/Engine.Texture2D'/Game/UI/Common/Atlas/Icon/ItemBg/PopupBig/bg_propbox_big_01.bg_propbox_big_01'",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Green] = "/Script/Engine.Texture2D'/Game/UI/Common/Atlas/Icon/ItemBg/PopupBig/bg_propbox_big_02.bg_propbox_big_02'",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Blue] = "/Script/Engine.Texture2D'/Game/UI/Common/Atlas/Icon/ItemBg/PopupBig/bg_propbox_big_03.bg_propbox_big_03'",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Purple] = "/Script/Engine.Texture2D'/Game/UI/Common/Atlas/Icon/ItemBg/PopupBig/bg_propbox_big_04.bg_propbox_big_04'",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Gold] = "/Script/Engine.Texture2D'/Game/UI/Common/Atlas/Icon/ItemBg/PopupBig/bg_propbox_big_05.bg_propbox_big_05'"
}
return SMC_BW_UrbanMemoryBookUI
