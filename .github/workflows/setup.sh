#!/bin/bash
mkdir -p app/src/main/java/com/mgg/incubator
mkdir -p app/src/main/assets
mkdir -p app/src/main/res/values

echo 'include ":app"' > settings.gradle
echo 'rootProject.name = "MGG"' >> settings.gradle

echo 'buildscript { repositories { google(); mavenCentral() }; dependencies { classpath "com.android.tools.build:gradle:7.2.1" } }' > build.gradle
echo 'allprojects { repositories { google(); mavenCentral(); maven { url "https://api.xposed.info/" } } }' >> build.gradle

echo 'apply plugin: "com.android.application"
android { 
    compileSdk 33
    defaultConfig { 
        applicationId "com.mgg.incubator"
        minSdk 24
        targetSdk 33 
    } 
}
dependencies { compileOnly "de.robv.android.xposed:api:82" }' > app/build.gradle

echo '<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="com.mgg.incubator">
    <application android:label="MGG Menu">
        <meta-data android:name="xposedmodule" android:value="true" />
        <meta-data android:name="xposeddescription" android:value="Auto Incubator" />
        <meta-data android:name="xposedminversion" android:value="93" />
    </application>
</manifest>' > app/src/main/AndroidManifest.xml

echo 'com.mgg.incubator.MainHook' > app/src/main/assets/xposed_init

echo 'package com.mgg.incubator;
import android.widget.Toast;
import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.XC_MethodHook;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.XposedHelpers;
import de.robv.android.xposed.callbacks.XC_LoadPackage.LoadPackageParam;
import android.app.Activity;
import android.os.Bundle;

public class MainHook implements IXposedHookLoadPackage {
    public void handleLoadPackage(LoadPackageParam lpparam) throws Throwable {
        if (!lpparam.packageName.equals("com.kobojo.mutants")) return;
        XposedBridge.log("MGG Incubator: Loaded!");
        XposedHelpers.findAndHookMethod("com.unity3d.player.UnityPlayerActivity", lpparam.classLoader, "onCreate", Bundle.class, new XC_MethodHook() {
            protected void afterHookedMethod(MethodHookParam param) throws Throwable {
                Activity act = (Activity) param.thisObject;
                act.runOnUiThread(() -> Toast.makeText(act, "MGG Incubator Active", Toast.LENGTH_SHORT).show());
            }
        });
    }
}' > app/src/main/java/com/mgg/incubator/MainHook.java
