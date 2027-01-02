package com.educationguide.eg;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.appcheck.FirebaseAppCheck;
import com.google.firebase.appcheck.playintegrity.PlayIntegrityAppCheckProviderFactory;

/** Gives the page a Play Integrity token, so Firebase knows the call comes from this app. */
@CapacitorPlugin(name = "EgAppCheck")
public class EgAppCheckPlugin extends Plugin {

    private static final String NAME = "eg-app-check";
    private FirebaseAppCheck check;

    private synchronized FirebaseAppCheck check(PluginCall call) {
        if (check == null) {
            FirebaseApp app = FirebaseApp.initializeApp(
                getContext(),
                new FirebaseOptions.Builder()
                    .setApiKey(call.getString("apiKey", ""))
                    .setApplicationId(call.getString("appId", ""))
                    .setProjectId(call.getString("projectId"))
                    .setGcmSenderId(call.getString("senderId"))
                    .build(),
                NAME
            );
            check = FirebaseAppCheck.getInstance(app);
            check.installAppCheckProviderFactory(PlayIntegrityAppCheckProviderFactory.getInstance());
        }
        return check;
    }

    @PluginMethod
    public void getToken(PluginCall call) {
        try {
            check(call)
                .getAppCheckToken(false)
                .addOnSuccessListener(t -> {
                    JSObject o = new JSObject();
                    o.put("token", t.getToken());
                    o.put("expireTimeMillis", t.getExpireTimeMillis());
                    call.resolve(o);
                })
                .addOnFailureListener(e -> call.reject(e.getMessage(), "app_check", e));
        } catch (Exception e) {
            call.reject(e.getMessage(), "app_check", e);
        }
    }
}
