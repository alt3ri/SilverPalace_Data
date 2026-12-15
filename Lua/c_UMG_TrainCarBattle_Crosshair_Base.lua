local c_UMG_TrainCarBattle_Crosshair_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TrainCarBattle_Crosshair_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairBg01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg01_CanvasPanel_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg01_CanvasPanel_Kill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg02_CanvasPanel_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg02_CanvasPanel_Kill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg03_CanvasPanel_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg03_CanvasPanel_Kill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg04_CanvasPanel_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg04_CanvasPanel_Kill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_Crosshair_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_TrainCarBattle_Crosshair_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_Crosshair_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_TrainCarBattle_Crosshair_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_Crosshair_Base:OnShow Please override this function on Controller")
end

function c_UMG_TrainCarBattle_Crosshair_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_Crosshair_Base:OnHidden Please override this function on Controller")
end

return c_UMG_TrainCarBattle_Crosshair_Base
