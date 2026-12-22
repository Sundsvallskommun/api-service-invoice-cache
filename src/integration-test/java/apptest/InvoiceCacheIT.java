package apptest;

import java.time.Duration;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.context.jdbc.Sql;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.mariadb.MariaDBContainer;
import org.testcontainers.mssqlserver.MSSQLServerContainer;
import org.testcontainers.utility.DockerImageName;
import se.sundsvall.dept44.test.annotation.wiremock.WireMockAppTestSuite;
import se.sundsvall.invoicecache.Application;

import static java.time.LocalDate.now;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.http.HttpMethod.GET;
import static org.springframework.http.HttpMethod.POST;
import static org.springframework.http.HttpStatus.CREATED;
import static org.springframework.http.HttpStatus.OK;

@WireMockAppTestSuite(files = "classpath:/InvoiceCache/", classes = Application.class)
@Sql({
	"/db/scripts/truncate.sql",
	"/db/scripts/testdata-downloadpdfs.sql"
})
@Testcontainers
class InvoiceCacheIT extends AbstractInvoiceCacheAppTest {

	@Container
	public static final MariaDBContainer invoiceDb = new MariaDBContainer(DockerImageName.parse(MARIADB_VERSION))
		.withDatabaseName("ms-invoicecache");
	@Container
	public static final MSSQLServerContainer raindanceDb = new MSSQLServerContainer(DockerImageName.parse(MSSQL_VERSION))
		.withInitScript("InvoiceCache/sql/init-raindance.sql");
	private static final String PATH = "/2281/invoices";
	private static final String REQUEST = "request.json";
	private static final String EXPECTED = "expected.json";

	static {
		raindanceDb.start();
		invoiceDb.start();
	}

	/**
	 * Get the url, user, and password from the container and set them in the context.
	 */
	@DynamicPropertySource
	static void registerProperties(final DynamicPropertyRegistry registry) {
		registry.add("spring.raindance-datasource.url", raindanceDb::getJdbcUrl);
		registry.add("spring.raindance-datasource.username", raindanceDb::getUsername);
		registry.add("spring.raindance-datasource.password", raindanceDb::getPassword);
		registry.add("spring.datasource.url", invoiceDb::getJdbcUrl);
		registry.add("spring.datasource.username", invoiceDb::getUsername);
		registry.add("spring.datasource.password", invoiceDb::getPassword);
	}

	@Override
	protected Optional<Duration> getSendRequestAndVerifyResponseDelay() {
		return Optional.of(Duration.ofSeconds(2L));
	}

	@Test
	void test1_findByOrganizationNumber() {
		assertThat(raindanceDb.isRunning()).isTrue();
		assertThat(invoiceDb.isRunning()).isTrue();
		setupCall()
			.withServicePath(PATH + "?page=1&limit=100&partyIds=fb2f0290-3820-11ed-a261-0242ac120002&partyIds=fb2f0290-3820-11ed-a261-0242ac120003")
			.withHttpMethod(GET)
			.withExpectedResponseStatus(OK)
			.withExpectedResponse(EXPECTED)
			.sendRequestAndVerifyResponse();
	}

	@Test
	void test2_findByOrgNumberAndDatesWithPaging_shouldFindBetweenDates() {
		assertThat(raindanceDb.isRunning()).isTrue();
		assertThat(invoiceDb.isRunning()).isTrue();
		setupCall()
			.withServicePath(PATH + "?page=1&limit=10&invoiceDateFrom=" + now().minusMonths(12) + "&invoiceDateTo=" + now().minusMonths(10) + "&partyIds=fb2f0290-3820-11ed-a261-0242ac120002")
			.withHttpMethod(GET)
			.withExpectedResponseStatus(OK)
			.withExpectedResponse(EXPECTED)
			.sendRequestAndVerifyResponse();
	}

	@Test
	void test3_findSingleInvoiceUsingAllFields_shouldFindByCriteria() {
		assertThat(raindanceDb.isRunning()).isTrue();
		assertThat(invoiceDb.isRunning()).isTrue();
		setupCall()
			.withServicePath(PATH + "?page=1&limit=100&invoiceDateFrom=" + now().minusMonths(11) + "&invoiceDateTo=" + now().minusMonths(10) + "&dueDateFrom=" + now().minusMonths(10) +
				"&dueDateTo=" + now().minusMonths(10) + "&partyIds=fb2f0290-3820-11ed-a261-0242ac120002&ocrNumber=34563464&invoiceNumbers=53626804")
			.withHttpMethod(GET)
			.withExpectedResponseStatus(OK)
			.withExpectedResponse(EXPECTED)
			.sendRequestAndVerifyResponse();
	}

	@Test
	void test4_noInvoiceFound_shouldReturnEmptyList() {
		assertThat(raindanceDb.isRunning()).isTrue();
		assertThat(invoiceDb.isRunning()).isTrue();
		setupCall()
			.withServicePath(PATH + "?page=1&limit=100&invoiceDateFrom=2022-08-09&invoiceDateTo=2022-08-09&partyIds=fb2f0290-3820-11ed-a261-0242ac120002&ocrNumber=34563464&invoiceNumber=53626804")
			.withHttpMethod(GET)
			.withExpectedResponseStatus(OK)
			.withExpectedResponse(EXPECTED)
			.sendRequestAndVerifyResponse();
	}

	@Test
	void test5_searchInvoice_withoutPartyID_shouldReturnWithoutPartyId() {
		assertThat(raindanceDb.isRunning()).isTrue();
		assertThat(invoiceDb.isRunning()).isTrue();
		setupCall()
			.withServicePath(PATH + "?page=1&limit=100&invoiceDateFrom=" + now().minusMonths(12) + "&invoiceDateTo=" + now().minusMonths(11) + "&invoiceNumbers=53626800")
			.withHttpMethod(GET)
			.withExpectedResponseStatus(OK)
			.withExpectedResponse(EXPECTED)
			.sendRequestAndVerifyResponse();
	}

	@Test
	void test6_importInvoice() {
		setupCall()
			.withServicePath(PATH)
			.withHttpMethod(POST)
			.withRequest(REQUEST)
			.withExpectedResponseStatus(CREATED)
			.withExpectedResponseHeader("Location", List.of("^" + PATH + "/(.*)$"))
			.sendRequestAndVerifyResponse();
	}

	@Test
	void test7_downloadSingleInvoicePdf_shouldReturnPdfFile() {
		assertThat(raindanceDb.isRunning()).isTrue();
		assertThat(invoiceDb.isRunning()).isTrue();
		setupCall()
			.withServicePath(PATH + "/single-issuer/SINGLE123/pdfs")
			.withHttpMethod(GET)
			.withExpectedResponseStatus(OK)
			.withExpectedResponseHeader("Content-Type", List.of("application/pdf"))
			.withExpectedResponseHeader("Content-Disposition", List.of("^attachment; filename=\".*\\.pdf\"$"))
			.sendRequestAndVerifyResponse();
	}

	@Test
	void test8_downloadMultipleInvoicePdfs_shouldReturnZipFile() {
		assertThat(raindanceDb.isRunning()).isTrue();
		assertThat(invoiceDb.isRunning()).isTrue();
		setupCall()
			.withServicePath(PATH + "/multi-issuer/MULTI123/pdfs")
			.withHttpMethod(GET)
			.withExpectedResponseStatus(OK)
			.withExpectedResponseHeader("Content-Type", List.of("application/zip"))
			.withExpectedResponseHeader("Content-Disposition", List.of("^attachment; filename=\".*\\.zip\"$"))
			.sendRequestAndVerifyResponse();
	}

	@Test
	void test9_findR2Invoices_shouldTranslateStatusAddressAndLegalId() {
		assertThat(raindanceDb.isRunning()).isTrue();
		assertThat(invoiceDb.isRunning()).isTrue();
		setupCall()
			.withServicePath(PATH + "?page=1&limit=100&partyIds=fb2f0290-3820-11ed-a261-0242ac120004")
			.withHttpMethod(GET)
			.withExpectedResponseStatus(OK)
			.withExpectedResponse(EXPECTED)
			.sendRequestAndVerifyResponse();
	}

}
