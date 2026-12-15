local c_UMG_TrainCarBattle_Magazine_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TrainCarBattle_Magazine_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Bullet01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet05_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet06_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet01_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet01_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet02_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet02_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet03_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet03_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet04_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet04_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet05_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet05_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet06_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet06_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_Magazine_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_TrainCarBattle_Magazine_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_Magazine_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_TrainCarBattle_Magazine_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_Magazine_Base:OnShow Please override this function on Controller")
end

function c_UMG_TrainCarBattle_Magazine_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_TrainCarBattle_Magazine_Base:OnHidden Please override this function on Controller")
end

return c_UMG_TrainCarBattle_Magazine_Base
