/*
Copyright (c) 2026 Jan Bakalar

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
of the Software, and to permit persons to whom the Software is furnished to do
so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/

package org.openth.game;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.DocumentsContract;
import android.util.Log;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

/**
 * First screen: unpacks the game's own files when the app is new or updated,
 * asks once for the player's Theme Hospital folder (copied into the app),
 * points config.txt at it and starts the game.
 */
public class LauncherActivity extends Activity {
    private static final String TAG = "OpenTH";
    private static final int PICK_FOLDER = 1;

    private TextView status;
    private Button pick;
    private final Handler ui = new Handler(Looper.getMainLooper());

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        LinearLayout box = new LinearLayout(this);
        box.setOrientation(LinearLayout.VERTICAL);
        box.setGravity(Gravity.CENTER);
        box.setBackgroundColor(Color.rgb(0x6B, 0x9E, 0x61));
        int pad = dp(32);
        box.setPadding(pad, pad, pad, pad);
        status = new TextView(this);
        status.setTextColor(Color.WHITE);
        status.setTextSize(TypedValue.COMPLEX_UNIT_SP, 18);
        status.setGravity(Gravity.CENTER);
        box.addView(status);
        pick = new Button(this);
        pick.setText(R.string.choose_folder);
        pick.setVisibility(View.GONE);
        pick.setOnClickListener(v -> chooseFolder());
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        lp.topMargin = dp(24);
        box.addView(pick, lp);
        setContentView(box);

        status.setText(R.string.preparing);
        new Thread(() -> {
            String error = null;
            try {
                unpackGameFiles();
            } catch (IOException e) {
                Log.e(TAG, "unpack failed", e);
                error = e.toString();
            }
            String err = error;
            ui.post(() -> {
                if (err != null) {
                    status.setText(getString(R.string.unpack_failed, err));
                } else {
                    checkThemeHospital();
                }
            });
        }).start();
    }

    private int dp(int v) {
        return Math.round(v * getResources().getDisplayMetrics().density);
    }

    // --- The game's own files ------------------------------------------------

    private static String readAll(InputStream in) throws IOException {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader r = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8))) {
            String line;
            while ((line = r.readLine()) != null) sb.append(line).append('\n');
        }
        return sb.toString().trim();
    }

    /** Unpacks assets/game.zip into files/game unless game.stamp says it is there. */
    private void unpackGameFiles() throws IOException {
        String stamp = readAll(getAssets().open("game.stamp"));
        File dir = Paths.gameDir(this);
        File have = new File(dir, "game.stamp");
        if (have.exists()) {
            try (InputStream in = new FileInputStream(have)) {
                if (readAll(in).equals(stamp)) return;
            }
        }
        deleteTree(dir);
        if (!dir.mkdirs()) throw new IOException("cannot create " + dir);
        String root = dir.getCanonicalPath() + File.separator;
        byte[] buf = new byte[1 << 16];
        try (ZipInputStream zip = new ZipInputStream(getAssets().open("game.zip"))) {
            ZipEntry e;
            while ((e = zip.getNextEntry()) != null) {
                File out = new File(dir, e.getName());
                if (!out.getCanonicalPath().startsWith(root)) throw new IOException("bad entry " + e.getName());
                if (e.isDirectory()) {
                    out.mkdirs();
                    continue;
                }
                out.getParentFile().mkdirs();
                try (OutputStream os = new FileOutputStream(out)) {
                    int n;
                    while ((n = zip.read(buf)) > 0) os.write(buf, 0, n);
                }
            }
        }
        try (OutputStream os = new FileOutputStream(have)) {
            os.write(stamp.getBytes(StandardCharsets.UTF_8));
        }
    }

    private static void deleteTree(File f) {
        File[] kids = f.listFiles();
        if (kids != null) for (File k : kids) deleteTree(k);
        f.delete();
    }

    // --- The player's Theme Hospital files ------------------------------------

    /** The folder that holds the original game's DATA folder, or null. */
    static File findInstall(File dir, int depth) {
        File[] kids = dir.listFiles();
        if (kids == null) return null;
        for (File k : kids) {
            if (k.isDirectory() && k.getName().equalsIgnoreCase("data")) {
                File[] data = k.listFiles();
                if (data != null) {
                    for (File d : data) {
                        if (d.getName().equalsIgnoreCase("vblk-0.tab")) return dir;
                    }
                }
            }
        }
        if (depth > 0) {
            for (File k : kids) {
                if (k.isDirectory()) {
                    File found = findInstall(k, depth - 1);
                    if (found != null) return found;
                }
            }
        }
        return null;
    }

    private void checkThemeHospital() {
        File install = findInstall(Paths.themeHospitalDir(this), 3);
        if (install == null) {
            status.setText(R.string.need_files);
            pick.setVisibility(View.VISIBLE);
            return;
        }
        try {
            writeConfig(install);
        } catch (IOException e) {
            status.setText(getString(R.string.unpack_failed, e.toString()));
            return;
        }
        startActivity(new Intent(this, OpenTHActivity.class));
        // (The game runs in a task of its own: this one goes from the recent
        // apps too, else a card of it stays there after the game's Exit; Jan,
        // 2026-12-21.)
        finishAndRemoveTask();
    }

    /** Sets theme_hospital_install in config.txt (the game fills in the rest). */
    private void writeConfig(File install) throws IOException {
        File cfg = Paths.configFile(this);
        cfg.getParentFile().mkdirs();
        String line = "theme_hospital_install = [[" + install.getAbsolutePath() + "]]";
        List<String> lines = new ArrayList<>();
        boolean found = false;
        if (cfg.exists()) {
            try (BufferedReader r = new BufferedReader(new InputStreamReader(
                    new FileInputStream(cfg), StandardCharsets.UTF_8))) {
                String l;
                while ((l = r.readLine()) != null) {
                    if (l.trim().startsWith("theme_hospital_install")) {
                        l = line;
                        found = true;
                    }
                    lines.add(l);
                }
            }
        } else {
            lines.add("-- Written by the OpenTH Android launcher; the game adds the rest.");
            lines.add("fullscreen = true");
            // A finger left at the screen's edge must not scroll the map.
            lines.add("prevent_edge_scrolling = true");
        }
        if (!found) lines.add(line);
        try (OutputStream os = new FileOutputStream(cfg)) {
            for (String l : lines) os.write((l + "\n").getBytes(StandardCharsets.UTF_8));
        }
    }

    private void chooseFolder() {
        Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE);
        startActivityForResult(i, PICK_FOLDER);
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != PICK_FOLDER || resultCode != RESULT_OK || data == null) return;
        Uri tree = data.getData();
        pick.setVisibility(View.GONE);
        status.setText(getString(R.string.copying, 0));
        new Thread(() -> {
            String error = null;
            try {
                File target = Paths.themeHospitalDir(this);
                deleteTree(target);
                target.mkdirs();
                int[] count = {0};
                copyTree(tree, DocumentsContract.getTreeDocumentId(tree), target, count, 0);
            } catch (Exception e) {
                Log.e(TAG, "copy failed", e);
                error = e.toString();
            }
            String err = error;
            ui.post(() -> {
                if (err != null) {
                    status.setText(getString(R.string.unpack_failed, err));
                    pick.setVisibility(View.VISIBLE);
                } else if (findInstall(Paths.themeHospitalDir(this), 3) == null) {
                    status.setText(R.string.not_th_folder);
                    pick.setVisibility(View.VISIBLE);
                } else {
                    checkThemeHospital();
                }
            });
        }).start();
    }

    /** Copies one folder of the picked tree (Storage Access Framework) into target. */
    private void copyTree(Uri tree, String docId, File target, int[] count, int depth) throws IOException {
        if (depth > 6) return;
        Uri children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, docId);
        String[] cols = {
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
        };
        try (android.database.Cursor c = getContentResolver().query(children, cols, null, null, null)) {
            if (c == null) return;
            while (c.moveToNext()) {
                String id = c.getString(0);
                String name = c.getString(1).replace('/', '_');
                String mime = c.getString(2);
                File out = new File(target, name);
                if (DocumentsContract.Document.MIME_TYPE_DIR.equals(mime)) {
                    out.mkdirs();
                    copyTree(tree, id, out, count, depth + 1);
                } else {
                    Uri doc = DocumentsContract.buildDocumentUriUsingTree(tree, id);
                    try (InputStream in = getContentResolver().openInputStream(doc);
                         OutputStream os = new FileOutputStream(out)) {
                        byte[] buf = new byte[1 << 16];
                        int n;
                        while ((n = in.read(buf)) > 0) os.write(buf, 0, n);
                    }
                    int done = ++count[0];
                    if (done % 25 == 0) ui.post(() -> status.setText(getString(R.string.copying, done)));
                }
            }
        }
    }
}
