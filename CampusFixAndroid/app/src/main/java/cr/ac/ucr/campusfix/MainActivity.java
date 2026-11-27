package cr.ac.ucr.campusfix;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.util.Base64;
import android.webkit.*;
import android.widget.Toast;
import java.io.OutputStream;
import java.io.IOException;

public class MainActivity extends Activity {
    private static final String HOST = "campusfix-19d22.web.app";
    private static final String HOME_URL = "https://" + HOST + "/";
    private static final String JSON_PREFIX = "data:application/json;base64,";
    private WebView web;
    private ValueCallback<Uri[]> pendingPhoto;
    private byte[] pendingExport;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        web = new WebView(this);
        setContentView(web);
        web.setOnApplyWindowInsetsListener((v, insets) -> {
            v.setPadding(insets.getSystemWindowInsetLeft(), insets.getSystemWindowInsetTop(),
                insets.getSystemWindowInsetRight(), insets.getSystemWindowInsetBottom());
            return insets.consumeSystemWindowInsets();
        });
        web.getSettings().setJavaScriptEnabled(true);
        web.getSettings().setDomStorageEnabled(true);
        web.getSettings().setAllowFileAccess(false);
        web.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
                Uri uri = request.getUrl();
                return request.isForMainFrame() && !("https".equals(uri.getScheme()) && HOST.equals(uri.getHost()));
            }
            @Override public void onReceivedError(WebView view, WebResourceRequest request, WebResourceError error) {
                if (request.isForMainFrame() && !isFinishing()) new AlertDialog.Builder(MainActivity.this)
                    .setMessage("No se pudo cargar CampusFix. Revise su conexión.")
                    .setPositiveButton("Reintentar", (dialog, button) -> web.loadUrl(HOME_URL))
                    .setNegativeButton("Salir", (dialog, button) -> finish()).show();
            }
        });
        web.setWebChromeClient(new WebChromeClient() {
            @Override public boolean onShowFileChooser(WebView view, ValueCallback<Uri[]> callback, FileChooserParams params) {
                if (pendingPhoto != null) pendingPhoto.onReceiveValue(null);
                pendingPhoto = callback;
                Intent pick = new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                    .setType("image/*").putExtra(Intent.EXTRA_MIME_TYPES, new String[]{"image/jpeg","image/png"});
                startActivityForResult(pick, 1);
                return true;
            }
        });
        web.setDownloadListener((url, agent, disposition, type, length) -> {
            if (!url.startsWith(JSON_PREFIX)) return;
            try {
                pendingExport = Base64.decode(url.substring(JSON_PREFIX.length()), Base64.DEFAULT);
                startActivityForResult(new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                    .setType("application/json").putExtra(Intent.EXTRA_TITLE, "campusfix_reportes.json"), 2);
            } catch (IllegalArgumentException error) { toast("Archivo no válido."); }
        });
        web.loadUrl(HOME_URL);
    }
    @Override protected void onActivityResult(int request, int result, Intent data) {
        super.onActivityResult(request, result, data);
        Uri uri = result == RESULT_OK && data != null ? data.getData() : null;
        if (request == 1 && pendingPhoto != null) {
            pendingPhoto.onReceiveValue(uri == null ? null : new Uri[]{uri});
            pendingPhoto = null;
        }
        if (request == 2 && pendingExport != null) {
            if (uri != null) {
                try (OutputStream out = getContentResolver().openOutputStream(uri, "wt")) {
                    if (out == null) throw new IOException();
                    out.write(pendingExport);
                } catch (IOException | SecurityException error) { toast("No se pudo guardar el archivo."); }
            }
            pendingExport = null;
        }
    }
    private void toast(String text) { Toast.makeText(this, text, Toast.LENGTH_SHORT).show(); }
    @Override public void onBackPressed() { if (web.canGoBack()) web.goBack(); else super.onBackPressed(); }
}
