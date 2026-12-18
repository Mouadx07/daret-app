package com.emsi.daret.config;

import com.emsi.daret.entity.*;
import com.emsi.daret.enums.*;
import com.emsi.daret.repository.*;
import com.emsi.daret.service.ScoreService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

/**
 * Jeu de démonstration (profil Spring « demo ») : Salma Bennani, neuf membres et trois darets.
 * Les données sont insérées directement par les repositories, sans la règle sur la date de début.
 * Idempotent : rien n'est fait si le compte de Salma existe déjà.
 */
@Slf4j
@Component
@Profile("demo")
@RequiredArgsConstructor
public class DemoSeeder implements CommandLineRunner {
    static final String SALMA_EMAIL = "salma.bennani@daret.ma";

    private final UserRepository userRepository;
    private final DaretRepository daretRepository;
    private final MembershipRepository membershipRepository;
    private final CycleRepository cycleRepository;
    private final ContributionRepository contributionRepository;
    private final NotificationRepository notificationRepository;
    private final ScoreService scoreService;
    private final PasswordEncoder encoder;

    @Value("${app.demo.password:}")
    private String demoPassword;

    private LocalDate today;
    private String passwordHash;

    @Override
    @Transactional
    public void run(String... args) {
        if (demoPassword == null || demoPassword.isBlank()) {
            log.warn("Profil demo actif mais DEMO_PASSWORD est vide : jeu de démonstration ignoré");
            return;
        }
        if (userRepository.existsByEmail(SALMA_EMAIL)) {
            log.info("Jeu de démonstration déjà présent");
            return;
        }
        today = LocalDate.now();
        passwordHash = encoder.encode(demoPassword);

        User salma = user("Salma Bennani", SALMA_EMAIL, "+212 661 234 567");
        User karim = user("Karim Bennani", "karim.bennani@daret.ma", "+212 662 118 204");
        User nadia = user("Nadia Ennaji", "nadia.ennaji@daret.ma", null);
        User youssef = user("Youssef Amrani", "youssef.amrani@daret.ma", "+212 670 552 913");
        User hamza = user("Hamza Mansouri", "hamza.mansouri@daret.ma", "+212 661 907 345");
        User imane = user("Imane Tazi", "imane.tazi@daret.ma", null);
        User omar = user("Omar Lahlou", "omar.lahlou@daret.ma", "+212 668 430 172");
        User rachid = user("Rachid Zerouali", "rachid.zerouali@daret.ma", null);
        User leila = user("Leila Kettani", "leila.kettani@daret.ma", "+212 675 281 640");
        User mehdi = user("Mehdi Fassi", "mehdi.fassi@daret.ma", null);

        // Ordre inverse : les listes sont triées de la plus récente à la plus ancienne
        Daret voyage = voyageChefchaouen(salma, nadia, imane, leila, omar);
        Daret emsi = colleguesEmsi(salma, youssef, imane, omar, leila, mehdi);
        Daret famille = familleBennani(salma, karim, nadia, youssef, hamza, imane, omar, rachid, leila, mehdi);

        notify(salma, NotificationType.ORDRE_FIXE, famille, true, famille.getDateTirage(),
                "L'ordre de passage de « Famille Bennani » est fixé : vous êtes en position 7.");
        notify(salma, NotificationType.ORDRE_FIXE, emsi, true, emsi.getDateTirage(),
                "L'ordre de passage de « Collègues EMSI » est fixé : vous êtes en position 4.");
        notify(salma, NotificationType.INVITATION, voyage, false, today.minusDays(1).atTime(18, 42),
                "Omar Lahlou souhaite rejoindre « Voyage Chefchaouen ».");
        notify(salma, NotificationType.RAPPEL_ECHEANCE, famille, false, today.atTime(8, 0),
                "Rappel : votre cotisation de 500.00 MAD pour « Famille Bennani » est due dans 4 jours.");
        notify(hamza, NotificationType.VOTRE_TOUR, famille, false, today.minusDays(12).atTime(21, 5),
                "C'est bientôt votre tour dans « Famille Bennani » : la cagnotte de 5000.00 MAD vous sera versée au tour 4.");

        List.of(salma, karim, nadia, youssef, hamza, imane, omar, rachid, leila, mehdi).forEach(scoreService::recompute);
        log.info("Jeu de démonstration créé : {}", SALMA_EMAIL);
    }

    // ---------------------------------------------------------------- darets

    /** 500 MAD par mois, 10 membres, tour 4 en cours (7/10 payé), Salma en position 7. */
    private Daret familleBennani(User salma, User karim, User nadia, User youssef, User hamza, User imane,
                                 User omar, User rachid, User leila, User mehdi) {
        LocalDate echeanceTour4 = today.plusDays(4);
        LocalDate debut = echeanceTour4.minusMonths(3);
        Daret d = daret("Famille Bennani", "500", Periodicite.MENSUELLE, debut, 10, "FAMBENNA",
                DaretStatus.EN_COURS, karim, debut.minusDays(6).atTime(20, 30));
        List<Membership> ordre = members(d, debut.minusDays(20),
                karim, nadia, youssef, hamza, imane, omar, salma, rachid, leila, mehdi);
        Set<User> enAttente = Set.of(salma, rachid, mehdi);
        cycles(d, ordre, 4, k -> debut.plusMonths(k - 1L), (k, u) -> k < 4 || !enAttente.contains(u),
                (k, u) -> k == 2 && u == rachid ? 5 : 0);
        return d;
    }

    /** 200 MAD par semaine, 6 membres, tour 2 en cours, Salma en position 4. */
    private Daret colleguesEmsi(User salma, User youssef, User imane, User omar, User leila, User mehdi) {
        LocalDate debut = today.plusDays(3).minusWeeks(1);
        Daret d = daret("Collègues EMSI", "200", Periodicite.HEBDOMADAIRE, debut, 6, "EMSICOLL",
                DaretStatus.EN_COURS, youssef, debut.minusDays(4).atTime(12, 15));
        List<Membership> ordre = members(d, debut.minusDays(10), youssef, imane, omar, salma, leila, mehdi);
        Set<User> payeTour2 = Set.of(youssef, imane, salma);
        cycles(d, ordre, 2, k -> debut.plusWeeks(k - 1L), (k, u) -> k < 2 || payeTour2.contains(u), (k, u) -> 0);
        return d;
    }

    /** 300 MAD par mois, ouverte, 5/8 inscrits, organisée par Salma, une demande en attente. */
    private Daret voyageChefchaouen(User salma, User nadia, User imane, User leila, User omar) {
        Daret d = daret("Voyage Chefchaouen", "300", Periodicite.MENSUELLE, today.plusMonths(1).withDayOfMonth(1), 8,
                "VOYCHEFC", DaretStatus.OUVERTE, salma, null);
        LocalDate adhesion = today.minusDays(9);
        for (User u : List.of(salma, nadia, imane, leila)) {
            membershipRepository.save(Membership.builder().user(u).daret(d).dateAdhesion(adhesion)
                    .statut(MemberStatus.ACTIF).build());
            adhesion = adhesion.plusDays(2);
        }
        membershipRepository.save(Membership.builder().user(omar).daret(d).dateAdhesion(today.minusDays(1))
                .statut(MemberStatus.EN_ATTENTE).build());
        return d;
    }

    // ---------------------------------------------------------------- utilitaires

    private User user(String nom, String email, String telephone) {
        return userRepository.findByEmail(email).orElseGet(() -> userRepository.save(User.builder()
                .nom(nom).email(email).motDePasse(passwordHash).telephone(telephone)
                .role(Role.MEMBRE).statut(UserStatus.ACTIF)
                .createdAt(today.minusMonths(5).atTime(10, 0))
                .build()));
    }

    private Daret daret(String nom, String montant, Periodicite periodicite, LocalDate debut, int nombre, String code,
                        DaretStatus statut, User organisateur, LocalDateTime dateTirage) {
        return daretRepository.save(Daret.builder()
                .nom(nom).montant(new BigDecimal(montant)).periodicite(periodicite).dateDebut(debut)
                .nombreMembres(nombre).codeInvitation(code).statut(statut).organisateur(organisateur)
                .dateTirage(dateTirage)
                .build());
    }

    /** Adhésions actives dans l'ordre de passage donné. */
    private List<Membership> members(Daret d, LocalDate adhesion, User... ordre) {
        List<Membership> result = new ArrayList<>();
        for (int i = 0; i < ordre.length; i++) {
            result.add(membershipRepository.save(Membership.builder().user(ordre[i]).daret(d)
                    .dateAdhesion(adhesion.plusDays(i % 4)).ordrePassage(i + 1).statut(MemberStatus.ACTIF).build()));
        }
        return result;
    }

    /**
     * Crée tous les tours et cotisations. Les tours avant tourActuel sont clôturés et payés,
     * le tour actuel est en cours ; paye(k, u) dit qui a déjà payé, retard(k, u) le retard en jours.
     */
    private void cycles(Daret d, List<Membership> ordre, int tourActuel,
                        java.util.function.IntFunction<LocalDate> echeance,
                        java.util.function.BiPredicate<Integer, User> paye,
                        java.util.function.ToIntBiFunction<Integer, User> retard) {
        BigDecimal cagnotte = d.getMontant().multiply(BigDecimal.valueOf(ordre.size()));
        for (int k = 1; k <= ordre.size(); k++) {
            CycleStatus statut = k < tourActuel ? CycleStatus.CLOTURE
                    : k == tourActuel ? CycleStatus.EN_COURS : CycleStatus.A_VENIR;
            LocalDate date = echeance.apply(k);
            Cycle c = cycleRepository.save(Cycle.builder().daret(d).numero(k).dateEcheance(date)
                    .cagnotte(cagnotte).beneficiaire(ordre.get(k - 1)).statut(statut).build());
            for (int i = 0; i < ordre.size(); i++) {
                Membership m = ordre.get(i);
                Contribution.ContributionBuilder b = Contribution.builder()
                        .cycle(c).membership(m).montant(d.getMontant()).statut(PaymentStatus.EN_ATTENTE);
                if (k <= tourActuel && paye.test(k, m.getUser())) {
                    int jours = retard.applyAsInt(k, m.getUser());
                    LocalDate jour = jours > 0 ? date.plusDays(jours) : date.minusDays(1L + (i % 5));
                    if (jour.isAfter(today)) {
                        jour = today;
                    }
                    b.statut(PaymentStatus.PAYE)
                            .datePaiement(jour.atTime(9 + i, (7 * i) % 60))
                            .codeRecu("REC-" + UUID.randomUUID().toString().replace("-", "").substring(0, 12).toUpperCase());
                }
                contributionRepository.save(b.build());
            }
        }
    }

    private void notify(User user, NotificationType type, Daret daret, boolean lue, LocalDateTime date, String message) {
        notificationRepository.save(Notification.builder()
                .user(user).type(type).daret(daret).lue(lue).dateEnvoi(date).message(message).build());
    }
}
