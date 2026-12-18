workspace.windowList().forEach(function(w){
  if(w.resourceClass=="org.kde.dolphin"||w.resourceClass=="dolphin"){ w.frameGeometry={x:130,y:130,width:1040,height:660}; }
  if(w.resourceClass=="systemsettings"||w.resourceClass=="org.kde.systemsettings"){ w.frameGeometry={x:700,y:210,width:1060,height:700}; }
  if(w.resourceClass=="org.kde.dolphin"||w.resourceClass=="dolphin"){ workspace.activeWindow=w; }
});
