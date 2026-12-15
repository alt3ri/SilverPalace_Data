local c_UMG_BigMap_Popup_HorseRace_BestScore_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Popup_HorseRace_BestScore_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_HorseRaceUI_Ranking_Txt_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRaceUI_Ranking_Txt_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRaceUI_Ranking_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_HorseRaceUI_Achievement_Txt_Best_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HorseRaceUI_Achievement_Txt_BestScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_BestScore_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_BestScore_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_BestScore_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_BestScore_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_BestScore_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Popup_HorseRace_BestScore_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_HorseRace_BestScore_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BigMap_Popup_HorseRace_BestScore_Base
