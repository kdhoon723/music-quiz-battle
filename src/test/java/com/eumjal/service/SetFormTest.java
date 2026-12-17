//20241476-김도훈-(2026-12-17)
package com.eumjal.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.List;

import org.junit.jupiter.api.Test;

import com.eumjal.util.ApiException;

class SetFormTest {

    @Test
    void 모양만_다른_태그와_정답은_하나로_합친다() {
        SetForm form = new SetForm(" MT 노래 ", null, false, List.of("#떼창", "떼창"),
                List.of(new SetForm.Item(1, 0, List.of("예뻤어", "예뻤 어!")))).check();

        assertEquals("MT 노래", form.title());
        assertEquals(List.of("떼창"), form.tags());
        assertEquals(List.of("예뻤어"), form.items().get(0).aliases());
    }

    @Test
    void 잘못된_값은_어느_칸인지_알려_준다() {
        assertEquals("title", wrongField("  ", List.of(), List.of()));
        assertEquals("tags", wrongField("t", List.of("1", "2", "3", "4", "5", "6"), List.of()));
        assertEquals("items", wrongField("t", List.of(), List.of(new SetForm.Item(1, 26_001, null))));
        assertEquals("items", wrongField("t", List.of(), List.of(new SetForm.Item(1, 0, List.of("!!")))));
        assertEquals("items",
                wrongField("t", List.of(), List.of(new SetForm.Item(1, 0, null), new SetForm.Item(1, 5, null))));
    }

    private static String wrongField(String title, List<String> tags, List<SetForm.Item> items) {
        return assertThrows(ApiException.class, new SetForm(title, "", true, tags, items)::check).getField();
    }
}
